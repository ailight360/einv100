<?php
ob_start();
require_once '../../includes/config.php';
require_once '../../includes/auth.php';
ob_clean();
header('Content-Type: application/json');

if (isset($_SESSION['is_active']) && !$_SESSION['is_active']) {
    http_response_code(401);
    echo json_encode(['success' => false, 'error' => 'Account deactivated.']);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verify_csrf();
}

$action = $_POST['action'] ?? $_GET['action'] ?? '';

if (!is_module_enabled('resin')) {
    json_response(['success' => false, 'error' => 'Module disabled.'], 403);
}

$BAG_KG = max(1, (int)(get_setting('resin_bag_kg', 25)));

/* ── Load Dynamic Columns directly out of DB ────────────── */
$stmt = db()->query("SELECT name FROM resin_types ORDER BY id ASC");
$resinCols = $stmt->fetchAll(PDO::FETCH_COLUMN);

try {
    switch ($action) {

        /* ── Add New Item Type Feature ─────────────────────────── */
        case 'add_type':
            require_perm('edit'); // Restrict to managers with configuration layout access
            $rawName = trim($_POST['name'] ?? '');
            
            // Format string into clean snake_case variables: "Low Density" -> "low_density"
            $name = strtolower(preg_replace('/[^A-Za-z0-9_]/', '_', $rawName));
            $label = strtoupper(str_replace('_', ' ', $name));
            
            if (empty($name)) {
                json_response(['success' => false, 'error' => 'Invalid name structure.'], 422);
            }
            
            // Check if column exists in configuration tracker table
            $chk = db()->prepare("SELECT COUNT(*) FROM resin_types WHERE name = ?");
            $chk->execute([$name]);
            if ($chk->fetchColumn() > 0) {
                json_response(['success' => false, 'error' => 'Item type already exists.'], 422);
            }
            
            // Step A: Register in config map table
            $ins = db()->prepare("INSERT INTO resin_types (name, label) VALUES (?, ?)");
            $ins->execute([$name, $label]);
            
            // Step B: Structural alteration mapping on master records data table
            db()->exec("ALTER TABLE `resin_records` ADD COLUMN `$name` DECIMAL(10,3) NOT NULL DEFAULT 0.000");
            
            log_activity('resin', 'update', "Added new dynamic resin item type: $label");
            json_response(['success' => true]);
            break;

        /* ── Remove Existing Item Type Feature ────────────────────── */
        case 'remove_type':
            require_perm('delete');
            $name = trim($_POST['name'] ?? '');
            
            if (!in_array($name, $resinCols)) {
                json_response(['success' => false, 'error' => 'Type item does not exist.'], 422);
            }
            
            // Step A: Drop config registration
            $del = db()->prepare("DELETE FROM resin_types WHERE name = ?");
            $del->execute([$name]);
            
            // Step B: Purge column data layout safely 
            db()->exec("ALTER TABLE `resin_records` DROP COLUMN `$name`");
            
            log_activity('resin', 'delete', "Removed dynamic resin item type: $name");
            json_response(['success' => true]);
            break;

        case 'save':
            require_perm('create');
            $date        = trim($_POST['date'] ?? '');
            $shift       = in_array($_POST['shift'] ?? '', ['day', 'night']) ? $_POST['shift'] : 'day';
            $transaction = in_array($_POST['transaction'] ?? '', ['in', 'out']) ? $_POST['transaction'] : 'in';
            $source_id   = !empty($_POST['source_id']) ? (int)$_POST['source_id'] : null;

            if (!$date || !\DateTime::createFromFormat('Y-m-d', $date))
                json_response(['success' => false, 'error' => 'Date is required.'], 422);

            $vals = [];
            $bags = 0;
            foreach ($resinCols as $col) {
                $v = max(0, (float)($_POST[$col] ?? 0));
                $vals[$col] = $v;
                $bags += $v;
            }
            if ($bags <= 0)
                json_response(['success' => false, 'error' => 'At least one bag quantity must be greater than zero.'], 422);
            $kgs = $bags * $BAG_KG;

            // Build query dynamically depending on active registered items
            $colsStr = implode(', ', array_map(fn($c) => "`$c`", $resinCols));
            $placeholders = implode(', ', array_fill(0, count($resinCols), '?'));

            $sql = "INSERT INTO resin_records (`date`, shift, `transaction`, source_id, $colsStr, bags, kgs) 
                    VALUES (?, ?, ?, ?, $placeholders, ?, ?)";
            
            $execParams = [$date, $shift, $transaction, $source_id];
            foreach ($resinCols as $col) { $execParams[] = $vals[$col]; }
            $execParams[] = $bags;
            $execParams[] = $kgs;

            db()->prepare($sql)->execute($execParams);
            $newId = (int)db()->lastInsertId();
            json_response(['success' => true, 'id' => $newId]);
            break;

        case 'update':
            require_perm('edit');
            $id          = (int)($_POST['id'] ?? 0);
            $date        = trim($_POST['date'] ?? '');
            $shift       = in_array($_POST['shift'] ?? '', ['day', 'night']) ? $_POST['shift'] : 'day';
            $transaction = in_array($_POST['transaction'] ?? '', ['in', 'out']) ? $_POST['transaction'] : 'in';
            $source_id   = !empty($_POST['source_id']) ? (int)$_POST['source_id'] : null;

            if (!$id) json_response(['success' => false, 'error' => 'Invalid ID.'], 422);

            $vals = [];
            $bags = 0;
            foreach ($resinCols as $col) {
                $v = max(0, (float)($_POST[$col] ?? 0));
                $vals[$col] = $v;
                $bags += $v;
            }
            $kgs = $bags * $BAG_KG;

            // Build dynamic dynamic update layout tracking fields string
            $setParts = array_map(fn($c) => "`$c`=?", $resinCols);
            $setStr = implode(', ', $setParts);

            $sql = "UPDATE resin_records SET `date`=?, shift=?, `transaction`=?, source_id=?, $setStr, bags=?, kgs=?, updated_at=NOW() WHERE id=?";
            
            $execParams = [$date, $shift, $transaction, $source_id];
            foreach ($resinCols as $col) { $execParams[] = $vals[$col]; }
            $execParams[] = $bags;
            $execParams[] = $kgs;
            $execParams[] = $id;

            db()->prepare($sql)->execute($execParams);
            json_response(['success' => true, 'id' => $id]);
            break;

        case 'delete':
            require_perm('delete');
            $id = (int)($_POST['id'] ?? 0);
            db()->prepare('DELETE FROM resin_records WHERE id=?')->execute([$id]);
            json_response(['success' => true]);
            break;

        case 'view':
            $id = (int)($_GET['id'] ?? 0);
            $stmt = db()->prepare('SELECT r.*, d.value AS source_name FROM resin_records r LEFT JOIN dropdown_values d ON r.source_id = d.id WHERE r.id = ?');
            $stmt->execute([$id]);
            json_response(['success' => true, 'row' => $stmt->fetch()]);
            break;

        case 'list':
            $page    = max(1, (int)($_GET['page']   ?? 1));
            $perPage = 20;
            $search  = trim($_GET['search'] ?? '');
            $txn     = trim($_GET['txn']    ?? '');
            $offset  = ($page - 1) * $perPage;

            $where  = '1=1';
            $params = [];

            if ($search) {
                $where   .= ' AND (r.`date` LIKE ? OR d.value LIKE ?)';
                $like     = "%$search%";
                $params   = [$like, $like];
            }
            if (in_array($txn, ['in', 'out'])) {
                $where   .= ' AND r.`transaction`=?';
                $params[] = $txn;
            }

            $cntStmt = db()->prepare("SELECT COUNT(*) FROM resin_records r LEFT JOIN dropdown_values d ON r.source_id=d.id WHERE $where");
            $cntStmt->execute($params);
            $total = (int)$cntStmt->fetchColumn();

            $stmt = db()->prepare("SELECT r.*, d.value AS source_name FROM resin_records r LEFT JOIN dropdown_values d ON r.source_id = d.id WHERE $where ORDER BY r.`date` DESC, r.id DESC LIMIT " . (int)$perPage . " OFFSET " . (int)$offset);
            $stmt->execute($params);
            json_response(['success' => true, 'rows' => $stmt->fetchAll(), 'total' => $total, 'page' => $page, 'per_page' => $perPage]);
            break;

        case 'summary':
            $data = ['in' => [], 'out' => [], 'total_in_bags' => 0, 'total_out_bags' => 0, 'net_bags' => 0, 'net_kgs' => 0];
            
            // Build summary select string dynamically
            $sumFields = implode(', ', array_map(fn($c) => "SUM(`$c`) `$c`", $resinCols));
            if (empty($sumFields)) { $sumFields = "0 as dummy"; }

            foreach (['in', 'out'] as $txn) {
                $stmt = db()->prepare("SELECT $sumFields, SUM(bags) bags, SUM(kgs) kgs FROM resin_records WHERE `transaction`=?");
                $stmt->execute([$txn]);
                $row         = $stmt->fetch();
                $data[$txn]  = $row;
                if ($txn === 'in')  $data['total_in_bags']  = (float)($row['bags'] ?? 0);
                if ($txn === 'out') $data['total_out_bags'] = (float)($row['bags'] ?? 0);
            }
            $data['net_bags'] = $data['total_in_bags'] - $data['total_out_bags'];
            $data['net_kgs']  = $data['net_bags'] * $BAG_KG;

            json_response(['success' => true, 'data' => $data]);
            break;

        default:
            json_response(['success' => false, 'error' => 'Unknown action.'], 400);
    }
} catch (\Throwable $e) {
    error_log('ajax_resin error: ' . $e->getMessage());
    json_response(['success' => false, 'error' => 'Server error: ' . $e->getMessage()], 500);
}