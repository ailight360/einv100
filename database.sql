-- ============================================================
--  Inventory ERP — COMBINED DATABASE SCHEMA (Single File)
--  Merges: database_master.sql + database_supplier.sql
--          + database_salary.sql
--
--  Compatible: MySQL 5.7+ / MariaDB 10.3+
--
--  ✅ USE THIS FILE FOR ALL INSTALLS (fresh & upgrades).
--     All statements use CREATE TABLE IF NOT EXISTS and
--     ALTER TABLE ... ADD COLUMN IF NOT EXISTS so it is
--     safe to re-run on an existing database.
--
--  Run Order:
--    1. This file only — it includes everything.
--    2. After deploy, run setup_admin.php to create the
--       first admin user interactively.
--
--  ⚠  Replaces all previous individual schema files.
-- ============================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET time_zone = "+00:00";


-- ============================================================
--  SECTION 1 — CORE TABLES
-- ============================================================

-- ── Dropdown Values ──────────────────────────────────────────
-- NOTE: The ENUM here is the final combined value from all modules.
--       (master + supplier_ledger + material module all extend this)
CREATE TABLE IF NOT EXISTS `dropdown_values` (
  `id`         INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `type`       ENUM('product','mfg','qty_uom','sources','material','supplier_product') NOT NULL,
  `value`      VARCHAR(150) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_type_value` (`type`,`value`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Group Products ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `group_products` (
  `id`          INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name`        VARCHAR(150) NOT NULL,
  `product1_id` INT(11) UNSIGNED NOT NULL,
  `product2_id` INT(11) UNSIGNED NOT NULL,
  `created_at`  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_gp_p1` (`product1_id`),
  KEY `fk_gp_p2` (`product2_id`),
  FOREIGN KEY (`product1_id`) REFERENCES `dropdown_values`(`id`) ON DELETE RESTRICT,
  FOREIGN KEY (`product2_id`) REFERENCES `dropdown_values`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Companies (customers / parties / suppliers) ──────────────
CREATE TABLE IF NOT EXISTS `companies` (
  `id`         INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `name`       VARCHAR(200) NOT NULL,
  `address`    TEXT,
  `mobile`     VARCHAR(30),
  `remarks`    TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Company Profile (own company for print header) ───────────
CREATE TABLE IF NOT EXISTS `company_profile` (
  `id`           INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `company_name` VARCHAR(200),
  `address`      TEXT,
  `mobile`       VARCHAR(30),
  `email`        VARCHAR(150),
  `logo`         VARCHAR(255),
  `updated_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO `company_profile` (`id`,`company_name`) VALUES (1,'RM ERP');

-- ── App Settings ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `app_settings` (
  `key_name`  VARCHAR(80) NOT NULL,
  `key_value` VARCHAR(255),
  PRIMARY KEY (`key_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO `app_settings` VALUES
  ('theme','light'),
  ('accent_color','#2563eb'),
  ('layout','auto'),
  ('pad_header_style','logo+name+contact'),
  ('pad_footer_style','company+docno+date'),
  ('pad_show_header_border','1'),
  ('pad_show_footer_border','1'),
  ('module_supplier_ledger','1'),
  ('salary_shift_hours','12'),
  ('salary_off_day','5');

-- ── Stock In Header ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `stock_in` (
  `id`         INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `date`       DATE NOT NULL,
  `shift`      ENUM('day','night') NOT NULL DEFAULT 'day',
  `mfg_id`     INT(11) UNSIGNED NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_si_mfg` (`mfg_id`),
  FOREIGN KEY (`mfg_id`) REFERENCES `dropdown_values`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Stock In Lines ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `stock_in_items` (
  `id`          INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `stock_in_id` INT(11) UNSIGNED NOT NULL,
  `row_type`    ENUM('single','group') NOT NULL DEFAULT 'single',
  `product_id`  INT(11) UNSIGNED,
  `group_id`    INT(11) UNSIGNED,
  `qty`         DECIMAL(12,3) DEFAULT 0,
  `qty_uom_id`  INT(11) UNSIGNED,
  `sort_order`  TINYINT UNSIGNED DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `fk_sii_si` (`stock_in_id`),
  FOREIGN KEY (`stock_in_id`) REFERENCES `stock_in`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`product_id`)  REFERENCES `dropdown_values`(`id`) ON DELETE RESTRICT,
  FOREIGN KEY (`group_id`)    REFERENCES `group_products`(`id`) ON DELETE RESTRICT,
  FOREIGN KEY (`qty_uom_id`)  REFERENCES `dropdown_values`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Stock Out Header ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `stock_out` (
  `id`           INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `date`         DATE NOT NULL,
  `invoice`      VARCHAR(80),
  `invoice_auto` TINYINT(1) DEFAULT 0,
  `company_id`   INT(11) UNSIGNED NOT NULL,
  `note`         TEXT,
  `total_pkg`    DECIMAL(10,3) DEFAULT NULL,
  `pkg_unit`     VARCHAR(40)   DEFAULT NULL,
  `print_company` TINYINT(1) UNSIGNED NOT NULL DEFAULT 1,
  `created_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_so_co` (`company_id`),
  FOREIGN KEY (`company_id`) REFERENCES `companies`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Stock Out Lines ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `stock_out_items` (
  `id`           INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `stock_out_id` INT(11) UNSIGNED NOT NULL,
  `row_type`     ENUM('single','group') NOT NULL DEFAULT 'single',
  `product_id`   INT(11) UNSIGNED,
  `group_id`     INT(11) UNSIGNED,
  `qty`          DECIMAL(12,3) DEFAULT 0,
  `qty_uom_id`   INT(11) UNSIGNED,
  `sort_order`   TINYINT UNSIGNED DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `fk_soi_so` (`stock_out_id`),
  FOREIGN KEY (`stock_out_id`) REFERENCES `stock_out`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`product_id`)   REFERENCES `dropdown_values`(`id`) ON DELETE RESTRICT,
  FOREIGN KEY (`group_id`)     REFERENCES `group_products`(`id`) ON DELETE RESTRICT,
  FOREIGN KEY (`qty_uom_id`)   REFERENCES `dropdown_values`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Resin Records ────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `resin_records` (
  `id`          INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `date`        DATE NOT NULL,
  `shift`       ENUM('day','night') NOT NULL DEFAULT 'day',
  `transaction` ENUM('in','out') NOT NULL DEFAULT 'in',
  `source_id`   INT(11) UNSIGNED,
  `pp`          DECIMAL(10,3) DEFAULT 0,
  `lldpe`       DECIMAL(10,3) DEFAULT 0,
  `hdpe`        DECIMAL(10,3) DEFAULT 0,
  `fg_pp`       DECIMAL(10,3) DEFAULT 0,
  `tpt`         DECIMAL(10,3) DEFAULT 0,
  `cc`          DECIMAL(10,3) DEFAULT 0,
  `bags`        DECIMAL(10,3) DEFAULT 0,
  `kgs`         DECIMAL(10,3) DEFAULT 0,
  `created_at`  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_rr_src` (`source_id`),
  FOREIGN KEY (`source_id`) REFERENCES `dropdown_values`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
--  SECTION 2 — SALES & BILLING
-- ============================================================

-- ── Quotations ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `quotations` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `company_id`  INT UNSIGNED NOT NULL,
  `quote_no`    VARCHAR(80)   NOT NULL,
  `quote_date`  DATE          NOT NULL,
  `valid_until` DATE,
  `subtotal`    DECIMAL(14,2) DEFAULT 0,
  `discount`    DECIMAL(14,2) DEFAULT 0,
  `tax_pct`     DECIMAL(6,2)  DEFAULT 0,
  `tax_amount`  DECIMAL(14,2) DEFAULT 0,
  `total`       DECIMAL(14,2) DEFAULT 0,
  `note`        TEXT,
  `terms`       TEXT,
  `status`      ENUM('draft','sent','accepted','rejected','expired') DEFAULT 'draft',
  `created_at`  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_qt_co`  (`company_id`),
  UNIQUE KEY `idx_qt_no` (`quote_no`),
  FOREIGN KEY (`company_id`) REFERENCES `companies`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Quotation Line Items ─────────────────────────────────────
CREATE TABLE IF NOT EXISTS `quotation_items` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `quote_id`    INT UNSIGNED NOT NULL,
  `description` VARCHAR(255) NOT NULL,
  `qty`         DECIMAL(12,3) DEFAULT 0,
  `unit`        VARCHAR(40)   DEFAULT '',
  `unit_price`  DECIMAL(14,4) DEFAULT 0,
  `line_total`  DECIMAL(14,2) DEFAULT 0,
  `note`        TEXT,
  `sort_order`  TINYINT UNSIGNED DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `fk_qi_qt` (`quote_id`),
  FOREIGN KEY (`quote_id`) REFERENCES `quotations`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Invoices ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `invoices` (
  `id`           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `stock_out_id` INT UNSIGNED,
  `invoice_type` ENUM('delivery','standalone','ledger') NOT NULL DEFAULT 'delivery',
  `manual_di_no` VARCHAR(50)   DEFAULT NULL,
  `company_id`   INT UNSIGNED NOT NULL,
  `invoice_no`   VARCHAR(80)   NOT NULL,
  `invoice_date` DATE          NOT NULL,
  `due_date`     DATE,
  `subtotal`     DECIMAL(14,2) DEFAULT 0,
  `discount`     DECIMAL(14,2) DEFAULT 0,
  `tax_pct`      DECIMAL(6,2)  DEFAULT 0,
  `tax_amount`   DECIMAL(14,2) DEFAULT 0,
  `total`        DECIMAL(14,2) DEFAULT 0,
  `amount_paid`  DECIMAL(14,2) DEFAULT 0,
  `balance_due`  DECIMAL(14,2) DEFAULT 0,
  `note`         TEXT,
  `status`       ENUM('draft','sent','partial','paid','void') DEFAULT 'draft',
  `print_company` TINYINT(1) UNSIGNED NOT NULL DEFAULT 1,
  `created_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_inv_so`  (`stock_out_id`),
  KEY `fk_inv_co`  (`company_id`),
  UNIQUE KEY `idx_inv_no` (`invoice_no`),
  FOREIGN KEY (`stock_out_id`) REFERENCES `stock_out`(`id`) ON DELETE RESTRICT,
  FOREIGN KEY (`company_id`)   REFERENCES `companies`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Invoice Line Items ───────────────────────────────────────
CREATE TABLE IF NOT EXISTS `invoice_items` (
  `id`                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `invoice_id`        INT UNSIGNED NOT NULL,
  `stock_out_item_id` INT UNSIGNED,
  `description`       VARCHAR(255) NOT NULL,
  `qty`               DECIMAL(12,3) DEFAULT 0,
  `unit`              VARCHAR(40)   DEFAULT '',
  `unit_price`        DECIMAL(14,4) DEFAULT 0,
  `line_total`        DECIMAL(14,2) DEFAULT 0,
  `sort_order`        TINYINT UNSIGNED DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `fk_ii_inv` (`invoice_id`),
  KEY `fk_ii_soi` (`stock_out_item_id`),
  FOREIGN KEY (`invoice_id`) REFERENCES `invoices`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`stock_out_item_id`) REFERENCES `stock_out_items`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Payments ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `payments` (
  `id`           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `invoice_id`   INT UNSIGNED NOT NULL,
  `company_id`   INT UNSIGNED NOT NULL,
  `payment_date` DATE         NOT NULL,
  `amount`       DECIMAL(14,2) NOT NULL,
  `method`       ENUM('cash','bank_transfer','cheque','other') DEFAULT 'cash',
  `reference`    VARCHAR(120)  DEFAULT '',
  `mr_no`        VARCHAR(30)   DEFAULT '',
  `note`         TEXT,
  `created_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_pay_inv` (`invoice_id`),
  KEY `fk_pay_co`  (`company_id`),
  FOREIGN KEY (`invoice_id`) REFERENCES `invoices`(`id`) ON DELETE RESTRICT,
  FOREIGN KEY (`company_id`) REFERENCES `companies`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
--  SECTION 3 — WORK ORDERS
-- ============================================================

CREATE TABLE IF NOT EXISTS `work_orders` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `company_id`    INT UNSIGNED NOT NULL,
  `wo_no`         VARCHAR(80)  NOT NULL,
  `title`         VARCHAR(200) NOT NULL,
  `order_date`    DATE         NOT NULL,
  `delivery_date` DATE,
  `status`        ENUM('pending','in_progress','ready','delivered','cancelled') DEFAULT 'pending',
  `priority`      ENUM('low','normal','high','urgent') DEFAULT 'normal',
  `note`          TEXT,
  `created_at`    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_wo_co` (`company_id`),
  KEY `idx_wo_no` (`wo_no`),
  FOREIGN KEY (`company_id`) REFERENCES `companies`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `work_order_items` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `wo_id`         INT UNSIGNED NOT NULL,
  `description`   VARCHAR(255) NOT NULL,
  `qty_ordered`   DECIMAL(12,3) DEFAULT 0,
  `qty_delivered` DECIMAL(12,3) DEFAULT 0,
  `unit`          VARCHAR(40)   DEFAULT '',
  `note`          TEXT,
  `sort_order`    TINYINT UNSIGNED DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `fk_woi_wo` (`wo_id`),
  FOREIGN KEY (`wo_id`) REFERENCES `work_orders`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `work_order_stock_out` (
  `id`           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `wo_id`        INT UNSIGNED NOT NULL,
  `stock_out_id` INT UNSIGNED NOT NULL,
  `linked_at`    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_wo_so` (`wo_id`,`stock_out_id`),
  KEY `fk_woso_wo` (`wo_id`),
  KEY `fk_woso_so` (`stock_out_id`),
  FOREIGN KEY (`wo_id`)        REFERENCES `work_orders`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`stock_out_id`) REFERENCES `stock_out`(`id`)   ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
--  SECTION 4 — CERTIFICATE OF ANALYSIS (COA)
-- ============================================================

CREATE TABLE IF NOT EXISTS `coa_records` (
  `id`           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `product_name` VARCHAR(255) NOT NULL,
  `challan_no`   VARCHAR(80)  NOT NULL,
  `challan_date` DATE         NOT NULL,
  `delivery_qty` INT UNSIGNED DEFAULT 0,
  `note`         TEXT,
  `status`       ENUM('draft','issued','approved') DEFAULT 'draft',
  `created_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_coa_challan` (`challan_no`),
  KEY `idx_coa_date`    (`challan_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `coa_parameters` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `coa_id`      INT UNSIGNED NOT NULL,
  `sl_no`       TINYINT UNSIGNED DEFAULT 0,
  `parameter`   VARCHAR(255) NOT NULL,
  `standard`    TEXT,
  `result`      TEXT,
  `method`      VARCHAR(100) DEFAULT 'Physical',
  `is_complied` TINYINT(1)  DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `fk_cp_coa` (`coa_id`),
  FOREIGN KEY (`coa_id`) REFERENCES `coa_records`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
--  SECTION 5 — PRINT PADS / LETTERHEADS
-- ============================================================

CREATE TABLE IF NOT EXISTS `print_pads` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name`          VARCHAR(120) NOT NULL,
  `company_name`  VARCHAR(200) DEFAULT NULL,
  `tagline`       VARCHAR(255) DEFAULT NULL,
  `logo`          VARCHAR(255) DEFAULT NULL,
  `header_img`    VARCHAR(255) DEFAULT NULL,
  `footer_img`    VARCHAR(255) DEFAULT NULL,
  `footer_address` TEXT        DEFAULT NULL,
  `footer_email`  VARCHAR(150) DEFAULT NULL,
  `footer_mobile` VARCHAR(30)  DEFAULT NULL,
  `footer_website` VARCHAR(200) DEFAULT NULL,
  `header_height` SMALLINT UNSIGNED DEFAULT 110,
  `footer_height` SMALLINT UNSIGNED DEFAULT 55,
  `is_default`    TINYINT(1) DEFAULT 0,
  `sort_order`    SMALLINT UNSIGNED DEFAULT 0,
  `created_at`    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
--  SECTION 6 — USERS (multi-user RBAC)
-- ============================================================

CREATE TABLE IF NOT EXISTS `users` (
  `id`            INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `username`      VARCHAR(80)  NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `full_name`     VARCHAR(150) NOT NULL DEFAULT '',
  `role`          ENUM('admin','editor','viewer') NOT NULL DEFAULT 'viewer',
  `email`         VARCHAR(150)  DEFAULT NULL,
  `mobile`        VARCHAR(30)   DEFAULT NULL,
  `designation`   VARCHAR(100)  DEFAULT NULL,
  `avatar`        VARCHAR(255)  DEFAULT NULL,
  `is_active`     TINYINT(1)    NOT NULL DEFAULT 1,
  `created_by`    INT(11) UNSIGNED DEFAULT NULL,
  `created_at`    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- SEC-08: Default admin seed removed from committed SQL.
-- Run the one-time setup script (setup_admin.php) after deploying to create the first admin
-- with a secure password you choose interactively. Never commit plaintext credentials here.


-- ============================================================
--  SECTION 7 — ACTIVITY LOG
-- ============================================================

CREATE TABLE IF NOT EXISTS `activity_log` (
  `id`         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`    INT(11) UNSIGNED NULL,
  `username`   VARCHAR(80)  NOT NULL DEFAULT '',
  `full_name`  VARCHAR(150) NOT NULL DEFAULT '',
  `module`     VARCHAR(40)  NOT NULL DEFAULT '',
  `action`     VARCHAR(40)  NOT NULL DEFAULT '',
  `detail`     TEXT         NOT NULL,
  `record_id`  INT(11) UNSIGNED NULL,
  `ip_address` VARCHAR(45)  NOT NULL DEFAULT '',
  `created_at` TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_al_user`    (`user_id`),
  KEY `idx_al_module`  (`module`),
  KEY `idx_al_action`  (`action`),
  KEY `idx_al_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
--  SECTION 8 — LOGIN RATE LIMITING
-- ============================================================

CREATE TABLE IF NOT EXISTS `login_attempts` (
  `id`           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `ip_address`   VARCHAR(45) NOT NULL,
  `username`     VARCHAR(80) NOT NULL DEFAULT '',
  `attempted_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_la_ip`   (`ip_address`, `attempted_at`),
  KEY `idx_la_user` (`username`, `attempted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
--  SECTION 9 — MATERIAL MODULE (replaces resin module)
-- ============================================================

-- Transaction header table
CREATE TABLE IF NOT EXISTS `material_records` (
  `id`          INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `date`        DATE NOT NULL,
  `shift`       ENUM('day','night') NOT NULL DEFAULT 'day',
  `transaction` ENUM('in','out') NOT NULL DEFAULT 'in',
  `source_id`   INT(11) UNSIGNED NULL,
  `total_qty`   DECIMAL(12,3) NOT NULL DEFAULT 0,
  `created_at`  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_mr_src` (`source_id`),
  FOREIGN KEY (`source_id`) REFERENCES `dropdown_values`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Line-items table
CREATE TABLE IF NOT EXISTS `material_record_items` (
  `id`          INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `record_id`   INT(11) UNSIGNED NOT NULL,
  `material_id` INT(11) UNSIGNED NOT NULL,
  `qty`         DECIMAL(12,3) NOT NULL DEFAULT 0,
  `uom_id`      INT(11) UNSIGNED NULL,
  PRIMARY KEY (`id`),
  KEY `fk_mri_rec` (`record_id`),
  KEY `fk_mri_mat` (`material_id`),
  FOREIGN KEY (`record_id`)   REFERENCES `material_records`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`material_id`) REFERENCES `dropdown_values`(`id`)  ON DELETE RESTRICT,
  FOREIGN KEY (`uom_id`)      REFERENCES `dropdown_values`(`id`)  ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
--  SECTION 10 — EXPENSE MODULE
-- ============================================================

-- Expense Categories
CREATE TABLE IF NOT EXISTS `expense_categories` (
  `id`         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name`       VARCHAR(120) NOT NULL,
  `sort_order` SMALLINT UNSIGNED DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_exp_cat_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Seed common categories (safe to re-run — INSERT IGNORE skips duplicates)
INSERT IGNORE INTO `expense_categories` (`name`, `sort_order`) VALUES
  ('Raw Material Purchase', 10),
  ('Utilities',             20),
  ('Transport / Freight',   30),
  ('Salary & Wages',        40),
  ('Repairs & Maintenance', 50),
  ('Office & Admin',        60),
  ('Miscellaneous',         70);

-- Expenses Header
CREATE TABLE IF NOT EXISTS `expenses` (
  `id`           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `expense_no`   VARCHAR(80)  NOT NULL,
  `expense_date` DATE         NOT NULL,
  `category_id`  INT UNSIGNED NOT NULL,
  `company_id`   INT UNSIGNED NULL,
  `amount`       DECIMAL(14,2) NOT NULL DEFAULT 0,
  `tax_pct`      DECIMAL(6,2)  DEFAULT 0,
  `tax_amount`   DECIMAL(14,2) DEFAULT 0,
  `total`        DECIMAL(14,2) NOT NULL DEFAULT 0,
  `method`       ENUM('cash','bank_transfer','cheque','other') DEFAULT 'cash',
  `reference`    VARCHAR(120)  DEFAULT '',
  `note`         TEXT,
  `status`       ENUM('draft','approved','void') DEFAULT 'draft',
  `created_by`   INT UNSIGNED  NULL,
  `created_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_exp_no` (`expense_no`),
  KEY `fk_exp_cat`  (`category_id`),
  KEY `fk_exp_co`   (`company_id`),
  KEY `fk_exp_user` (`created_by`),
  FOREIGN KEY (`category_id`) REFERENCES `expense_categories`(`id`) ON DELETE RESTRICT,
  FOREIGN KEY (`company_id`)  REFERENCES `companies`(`id`)           ON DELETE SET NULL,
  FOREIGN KEY (`created_by`)  REFERENCES `users`(`id`)               ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Expense Line Items
CREATE TABLE IF NOT EXISTS `expense_items` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `expense_id`  INT UNSIGNED NOT NULL,
  `description` VARCHAR(255) NOT NULL,
  `qty`         DECIMAL(12,3) DEFAULT 1,
  `unit`        VARCHAR(40)   DEFAULT '',
  `unit_price`  DECIMAL(14,4) DEFAULT 0,
  `line_total`  DECIMAL(14,2) DEFAULT 0,
  `sort_order`  TINYINT UNSIGNED DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `fk_ei_exp` (`expense_id`),
  FOREIGN KEY (`expense_id`) REFERENCES `expenses`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
--  SECTION 11 — SUPPLIER LEDGER MODULE
-- ============================================================

-- ── supplier_invoices ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `supplier_invoices` (
  `id`           INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  `supplier_id`  INT UNSIGNED   NOT NULL,
  `invoice_no`   VARCHAR(60)    NOT NULL,
  `invoice_date` DATE           NOT NULL,
  `due_date`     DATE           DEFAULT NULL,
  `ref_no`       VARCHAR(80)    DEFAULT '',
  `subtotal`     DECIMAL(14,2)  DEFAULT 0,
  `discount`     DECIMAL(14,2)  DEFAULT 0,
  `tax_pct`      DECIMAL(6,2)   DEFAULT 0,
  `tax_amount`   DECIMAL(14,2)  DEFAULT 0,
  `total`        DECIMAL(14,2)  DEFAULT 0,
  `amount_paid`  DECIMAL(14,2)  DEFAULT 0,
  `balance_due`  DECIMAL(14,2)  DEFAULT 0,
  `status`       ENUM('draft','received','partial','paid','void') DEFAULT 'draft',
  `note`         TEXT           DEFAULT NULL,
  `created_by`   INT UNSIGNED   DEFAULT NULL,
  `created_at`   DATETIME       DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   DATETIME       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_supp_inv_no` (`invoice_no`),
  KEY `idx_si_supplier`  (`supplier_id`),
  KEY `idx_si_date`      (`invoice_date`),
  KEY `idx_si_status`    (`status`),
  FOREIGN KEY (`supplier_id`) REFERENCES `companies`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── supplier_invoice_items ───────────────────────────────────
CREATE TABLE IF NOT EXISTS `supplier_invoice_items` (
  `id`          INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  `invoice_id`  INT UNSIGNED   NOT NULL,
  `product_id`  INT UNSIGNED   DEFAULT NULL,
  `description` VARCHAR(255)   NOT NULL DEFAULT '',
  `qty`         DECIMAL(12,3)  DEFAULT 0,
  `unit`        VARCHAR(40)    DEFAULT '',
  `unit_price`  DECIMAL(14,4)  DEFAULT 0,
  `line_total`  DECIMAL(14,2)  DEFAULT 0,
  `sort_order`  TINYINT UNSIGNED DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `fk_sii_inv`  (`invoice_id`),
  KEY `fk_sii_prod` (`product_id`),
  FOREIGN KEY (`invoice_id`) REFERENCES `supplier_invoices`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`product_id`) REFERENCES `dropdown_values`(`id`)   ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── supplier_payments ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `supplier_payments` (
  `id`           INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  `invoice_id`   INT UNSIGNED   NOT NULL,
  `supplier_id`  INT UNSIGNED   NOT NULL,
  `payment_date` DATE           NOT NULL,
  `amount`       DECIMAL(14,2)  NOT NULL,
  `method`       ENUM('cash','bank_transfer','cheque','other') DEFAULT 'cash',
  `voucher_no`   VARCHAR(60)    DEFAULT '',
  `reference`    VARCHAR(120)   DEFAULT '',
  `note`         TEXT           DEFAULT NULL,
  `created_at`   DATETIME       DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_sp_inv`  (`invoice_id`),
  KEY `fk_sp_supp` (`supplier_id`),
  FOREIGN KEY (`invoice_id`)  REFERENCES `supplier_invoices`(`id`) ON DELETE RESTRICT,
  FOREIGN KEY (`supplier_id`) REFERENCES `companies`(`id`)          ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
--  SECTION 12 — SALARY MODULE
-- ============================================================

-- ── employees ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `employees` (
  `id`          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `emp_code`    VARCHAR(30)   DEFAULT NULL,
  `full_name`   VARCHAR(150)  NOT NULL,
  `designation` VARCHAR(100)  DEFAULT NULL,
  `mobile`      VARCHAR(30)   DEFAULT NULL,
  `address`     TEXT          DEFAULT NULL,
  `join_date`   DATE          DEFAULT NULL,
  `is_active`   TINYINT(1)    NOT NULL DEFAULT 1,
  `created_by`  INT UNSIGNED  DEFAULT NULL,
  `created_at`  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  `updated_at`  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_emp_code` (`emp_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── salary_packages ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `salary_packages` (
  `id`             INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `employee_id`    INT UNSIGNED  NOT NULL,
  `effective_from` DATE          NOT NULL,
  `basic`          DECIMAL(12,2) NOT NULL DEFAULT 0,
  `house_rent`     DECIMAL(12,2) NOT NULL DEFAULT 0,
  `breakfast`      DECIMAL(12,2) NOT NULL DEFAULT 0,
  `mobile`         DECIMAL(12,2) NOT NULL DEFAULT 0,
  `total_monthly`  DECIMAL(12,2) GENERATED ALWAYS AS
                     (`basic`+`house_rent`+`breakfast`+`mobile`) STORED,
  `created_by`     INT UNSIGNED  DEFAULT NULL,
  `created_at`     TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_sp_eff` (`employee_id`, `effective_from`),
  KEY `fk_sp_emp` (`employee_id`),
  FOREIGN KEY (`employee_id`) REFERENCES `employees`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── salary_months ─────────────────────────────────────────────
-- One row per employee per month. Locked on status = 'saved'.
CREATE TABLE IF NOT EXISTS `salary_months` (
  `id`               INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `employee_id`      INT UNSIGNED  NOT NULL,
  `sal_year`         SMALLINT      NOT NULL,
  `sal_month`        TINYINT       NOT NULL,
  `package_id`       INT UNSIGNED  NOT NULL,
  `month_days`       TINYINT       NOT NULL,
  `friday_count`     TINYINT       NOT NULL,
  `days_worked`      TINYINT       NOT NULL DEFAULT 0,
  `leave_days`       TINYINT       NOT NULL DEFAULT 0,
  `absent_days`      TINYINT       NOT NULL DEFAULT 0,
  `ot_hours`         DECIMAL(6,2)  NOT NULL DEFAULT 0,
  `daily_rate`       DECIMAL(12,4) NOT NULL,
  `paid_days`        TINYINT       NOT NULL,
  `salary_earned`    DECIMAL(12,2) NOT NULL,
  `ot_pay`           DECIMAL(12,2) NOT NULL DEFAULT 0,
  `bonus`            DECIMAL(12,2) NOT NULL DEFAULT 0,
  `gross_pay`        DECIMAL(12,2) NOT NULL,
  `advance_deducted` DECIMAL(12,2) NOT NULL DEFAULT 0,
  `due_brought_fwd`  DECIMAL(12,2) NOT NULL DEFAULT 0,
  `net_pay`          DECIMAL(12,2) NOT NULL,
  `due_carried_fwd`  DECIMAL(12,2) NOT NULL DEFAULT 0,
  `status`           ENUM('draft','saved','approved') NOT NULL DEFAULT 'draft',
  `processed_by`     INT UNSIGNED  DEFAULT NULL,
  `processed_at`     TIMESTAMP     DEFAULT NULL,
  `created_at`       TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_emp_month` (`employee_id`,`sal_year`,`sal_month`),
  KEY `fk_sm_emp` (`employee_id`),
  FOREIGN KEY (`employee_id`) REFERENCES `employees`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`package_id`)  REFERENCES `salary_packages`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── salary_advances ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `salary_advances` (
  `id`           INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `employee_id`  INT UNSIGNED  NOT NULL,
  `given_date`   DATE          NOT NULL,
  `amount`       DECIMAL(12,2) NOT NULL,
  `deduct_year`  SMALLINT      NOT NULL,
  `deduct_month` TINYINT       NOT NULL,
  `note`         VARCHAR(255)  DEFAULT NULL,
  `status`       ENUM('pending','deducted') NOT NULL DEFAULT 'pending',
  `created_by`   INT UNSIGNED  DEFAULT NULL,
  `created_at`   TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_sadv_emp` (`employee_id`),
  FOREIGN KEY (`employee_id`) REFERENCES `employees`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- ============================================================
--  SECTION 13 — PERFORMANCE INDEXES
-- ============================================================

-- Core stock / inventory
CREATE INDEX IF NOT EXISTS idx_si_date     ON stock_in(date);
CREATE INDEX IF NOT EXISTS idx_si_mfg      ON stock_in(mfg_id);
CREATE INDEX IF NOT EXISTS idx_so_date     ON stock_out(date);
CREATE INDEX IF NOT EXISTS idx_so_co       ON stock_out(company_id);
CREATE INDEX IF NOT EXISTS idx_rr_date     ON resin_records(date);
CREATE INDEX IF NOT EXISTS idx_rr_txn      ON resin_records(transaction);
CREATE INDEX IF NOT EXISTS idx_sii_sid     ON stock_in_items(stock_in_id);
CREATE INDEX IF NOT EXISTS idx_soi_soid    ON stock_out_items(stock_out_id);

-- Sales / billing
CREATE INDEX IF NOT EXISTS idx_qt_co       ON quotations(company_id);
CREATE INDEX IF NOT EXISTS idx_qt_status   ON quotations(status);
CREATE INDEX IF NOT EXISTS idx_qt_date     ON quotations(quote_date);
CREATE INDEX IF NOT EXISTS idx_inv_co      ON invoices(company_id);
CREATE INDEX IF NOT EXISTS idx_inv_status  ON invoices(status);
CREATE INDEX IF NOT EXISTS idx_inv_date    ON invoices(invoice_date);
CREATE INDEX IF NOT EXISTS idx_inv_type    ON invoices(invoice_type);
CREATE INDEX IF NOT EXISTS idx_pay_co      ON payments(company_id);
CREATE INDEX IF NOT EXISTS idx_pay_date    ON payments(payment_date);

-- Work orders
CREATE INDEX IF NOT EXISTS idx_wo_co       ON work_orders(company_id);
CREATE INDEX IF NOT EXISTS idx_wo_status   ON work_orders(status);
CREATE INDEX IF NOT EXISTS idx_wo_date     ON work_orders(order_date);

-- Material module
CREATE INDEX IF NOT EXISTS idx_mr_date     ON material_records(date);
CREATE INDEX IF NOT EXISTS idx_mr_txn      ON material_records(transaction);
CREATE INDEX IF NOT EXISTS idx_mri_mat     ON material_record_items(material_id);

-- Expense module
CREATE INDEX IF NOT EXISTS idx_exp_date    ON expenses(expense_date);
CREATE INDEX IF NOT EXISTS idx_exp_cat     ON expenses(category_id);
CREATE INDEX IF NOT EXISTS idx_exp_status  ON expenses(status);
CREATE INDEX IF NOT EXISTS idx_ei_exp      ON expense_items(expense_id);


-- ============================================================
--  SECTION 14 — MIGRATION BLOCK
--  Safe to run on any existing install (handles all prior versions).
--  All ALTER statements use IF NOT EXISTS / MODIFY safely.
-- ============================================================

-- ── Company Profile extended fields ──────────────────────────
ALTER TABLE `company_profile`
  ADD COLUMN IF NOT EXISTS `slogan`         VARCHAR(300) DEFAULT NULL AFTER `logo`,
  ADD COLUMN IF NOT EXISTS `company_name_2` VARCHAR(200) DEFAULT NULL AFTER `slogan`,
  ADD COLUMN IF NOT EXISTS `logo_2`         VARCHAR(255) DEFAULT NULL AFTER `company_name_2`,
  ADD COLUMN IF NOT EXISTS `slogan_2`       VARCHAR(300) DEFAULT NULL AFTER `logo_2`,
  ADD COLUMN IF NOT EXISTS `website`        VARCHAR(200) DEFAULT NULL AFTER `email`,
  ADD COLUMN IF NOT EXISTS `theme_color`    VARCHAR(20)  DEFAULT '#0969da' AFTER `website`,
  ADD COLUMN IF NOT EXISTS `theme_color_2`  VARCHAR(20)  DEFAULT '#7c3aed' AFTER `theme_color`;

-- ── Invoices migrations ───────────────────────────────────────
ALTER TABLE `invoices`
  ADD COLUMN IF NOT EXISTS `amount_paid`   DECIMAL(14,2) DEFAULT 0        AFTER `total`,
  ADD COLUMN IF NOT EXISTS `balance_due`   DECIMAL(14,2) DEFAULT 0        AFTER `amount_paid`;

-- Backfill amount_paid / balance_due from existing payments (idempotent)
UPDATE `invoices` i
SET
  `amount_paid` = COALESCE((SELECT SUM(p.amount) FROM `payments` p WHERE p.invoice_id = i.id), 0),
  `balance_due` = i.total - COALESCE((SELECT SUM(p.amount) FROM `payments` p WHERE p.invoice_id = i.id), 0)
WHERE `amount_paid` = 0 AND `total` > 0;

-- ── payments.mr_no ───────────────────────────────────────────
ALTER TABLE `payments` ADD COLUMN IF NOT EXISTS `mr_no` VARCHAR(30) DEFAULT '' AFTER `reference`;

-- ── Remove legacy quote_id FK from invoices if present ───────
SET @fk_inv_qt = (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='invoices' AND CONSTRAINT_NAME='fk_inv_qt');
SET @sql = IF(@fk_inv_qt>0,
  'ALTER TABLE `invoices` DROP FOREIGN KEY `fk_inv_qt`','SELECT 1');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

SET @col_qt = (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='invoices' AND COLUMN_NAME='quote_id');
SET @sql = IF(@col_qt>0,
  'ALTER TABLE `invoices` DROP COLUMN `quote_id`','SELECT 1');
PREPARE s FROM @sql; EXECUTE s; DEALLOCATE PREPARE s;

-- ── Salary module data migration (rename old ENUM values) ─────
DROP PROCEDURE IF EXISTS _salary_migrate;
DELIMITER $$
CREATE PROCEDURE _salary_migrate()
BEGIN

  -- 1. Rename ENUM values in existing data
  IF EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'salary_months'
  ) THEN
    UPDATE `salary_months` SET `status` = 'saved'    WHERE `status` = 'processed';
    UPDATE `salary_months` SET `status` = 'approved' WHERE `status` = 'paid';

    ALTER TABLE `salary_months`
      MODIFY COLUMN `status`
        ENUM('draft','saved','approved') NOT NULL DEFAULT 'draft';
  END IF;

  -- 2. Add bonus column if missing
  IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME   = 'salary_months'
      AND COLUMN_NAME  = 'bonus'
  ) THEN
    ALTER TABLE `salary_months`
      ADD COLUMN `bonus` DECIMAL(12,2) NOT NULL DEFAULT 0
      AFTER `ot_pay`;
  END IF;

  -- 3. Add unique constraints if missing (upgrade from pre-phase6)
  IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME   = 'employees'
      AND INDEX_NAME   = 'uniq_emp_code'
  ) THEN
    ALTER TABLE `employees` ADD UNIQUE KEY `uniq_emp_code` (`emp_code`);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME   = 'salary_packages'
      AND INDEX_NAME   = 'uniq_sp_eff'
  ) THEN
    ALTER TABLE `salary_packages` ADD UNIQUE KEY `uniq_sp_eff` (`employee_id`, `effective_from`);
  END IF;

END$$
DELIMITER ;
CALL _salary_migrate();
DROP PROCEDURE IF EXISTS _salary_migrate;

-- ── Note: create uploads/ sub-directories on your server ─────
-- mkdir -p uploads/logos && chmod 755 uploads/logos
-- mkdir -p uploads/avatars && chmod 755 uploads/avatars

-- ============================================================
--  END OF COMBINED SCHEMA
-- ============================================================
