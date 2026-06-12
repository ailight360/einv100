<?php
// includes/module_map.php — Central module registry
// Used by: header.php (nav filtering) and settings (Module Manager UI).
//
// Keys must match the nav $active strings used in include_layout_header().
//   label      → Display name
//   group      → Nav section heading
//   icon       → SVG icon ID (from icons.svg, no 'icon-' prefix needed for display)
//   depends_on → Keys of modules THIS module requires to function fully
//   admin_only → Only shown / accessible to admins
//   desc       → Short description for Module Manager UI

return [

    /* ── Inventory ──────────────────────────────────────── */
    'inventory' => [
        'label'      => 'Inventory',
        'group'      => 'Inventory',
        'icon'       => 'box',
        'depends_on' => [],
        'admin_only' => false,
        'desc'       => 'Product stock levels, ledger, and group product tracking.',
    ],
    'resin' => [
        'label'      => 'Resin',
        'group'      => 'Inventory',
        'icon'       => 'flask',
        'depends_on' => [],
        'admin_only' => false,
        'desc'       => 'Resin shift records (PP, LLDPE, HDPE, FG PP, TPT, CC).',
    ],
    'material' => [
        'label'      => 'Material',
        'group'      => 'Inventory',
        'icon'       => 'grid',
        'depends_on' => [],
        'admin_only' => false,
        'desc'       => 'Material consumption and production records.',
    ],

    /* ── Stock Transactions ─────────────────────────────── */
    'coa' => [
        'label'      => 'COA',
        'group'      => 'Stock Transactions',
        'icon'       => 'clipboard-check',
        'depends_on' => [],
        'admin_only' => false,
        'desc'       => 'Certificate of Analysis records for quality control.',
    ],
    'stock_in' => [
        'label'      => 'Goods Received',
        'group'      => 'Stock Transactions',
        'icon'       => 'align-top',
        'depends_on' => ['inventory'],
        'admin_only' => false,
        'desc'       => 'Goods received notes (GRN / stock-in). Requires Inventory.',
    ],
    'stock_out' => [
        'label'      => 'Delivery Invoice',
        'group'      => 'Stock Transactions',
        'icon'       => 'align-bottom',
        'depends_on' => ['inventory'],
        'admin_only' => false,
        'desc'       => 'Delivery invoices (stock-out). Requires Inventory. Also used by Work Orders and delivery-linked billing invoices.',
    ],
    'work_order' => [
        'label'      => 'Work Orders',
        'group'      => 'Stock Transactions',
        'icon'       => 'note',
        'depends_on' => ['stock_out'],
        'admin_only' => false,
        'desc'       => 'Production work orders linked to delivery invoices. Requires Delivery Invoice.',
    ],

    /* ── Purchases ──────────────────────────────────────── */
    'supplier_ledger' => [
        'label'      => 'Supplier Ledger',
        'group'      => 'Purchases',
        'icon'       => 'truck',
        'depends_on' => [],
        'admin_only' => false,
        'desc'       => 'Standalone purchase invoices and supplier payment tracking. Uses shared company/party list.',
    ],

    /* ── Sales & Billing ────────────────────────────────── */
    'quotation' => [
        'label'      => 'Quotations',
        'group'      => 'Sales & Billing',
        'icon'       => 'file-lines',
        'depends_on' => [],
        'admin_only' => false,
        'desc'       => 'Customer quotations and price proposals.',
    ],
    'billing' => [
        'label'      => 'Billing Invoices',
        'group'      => 'Sales & Billing',
        'icon'       => 'credit-card',
        'depends_on' => [],
        'admin_only' => false,
        'desc'       => 'Billing invoices (direct or delivery-linked) and payment collection. Required by Party Ledger.',
    ],
    'billing_stmt' => [
        'label'      => 'Party Ledger',
        'group'      => 'Sales & Billing',
        'icon'       => 'list',
        'depends_on' => ['billing'],
        'admin_only' => false,
        'desc'       => 'Party-wise receivables ledger. Requires Billing Invoices.',
    ],
    'expense' => [
        'label'      => 'Expenses',
        'group'      => 'Sales & Billing',
        'icon'       => 'receipt',
        'depends_on' => [],
        'admin_only' => false,
        'desc'       => 'Expense vouchers with category-based tracking and reporting.',
    ],

    /* ── HR ─────────────────────────────────────────────── */
    'salary' => [
        'label'      => 'HR / Salary',
        'group'      => 'HR',
        'icon'       => 'users',
        'depends_on' => [],
        'admin_only' => false,
        'desc'       => 'Employee management, monthly salary processing, and advance tracking.',
    ],

    /* ── System ─────────────────────────────────────────── */
    'activity_log' => [
        'label'      => 'Audit Log',
        'group'      => 'System',
        'icon'       => 'file-text',
        'depends_on' => [],
        'admin_only' => true,
        'desc'       => 'System-wide activity audit trail. Admin access only.',
    ],
];
