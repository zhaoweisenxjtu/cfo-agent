-- ============================================
-- AI CFO Agent 完整数据库 Schema v1.0
-- ============================================

-- ═══════════════════════════════════════════
-- ① 会计科目表
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS chart_of_accounts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    type TEXT NOT NULL CHECK(type IN (
        'asset', 'liability', 'equity', 'revenue', 'expense'
    )),
    normal_balance TEXT NOT NULL CHECK(normal_balance IN ('debit', 'credit')),
    parent_id INTEGER REFERENCES chart_of_accounts(id),
    is_active BOOLEAN DEFAULT TRUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ② 记账凭证
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS journal_entries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    voucher_no TEXT NOT NULL UNIQUE,
    entry_date DATE NOT NULL,
    description TEXT NOT NULL,
    project_id INTEGER REFERENCES projects(id),
    attachment_type TEXT,
    attachment_ref TEXT,
    amount_total DECIMAL(18,2) NOT NULL,
    status TEXT DEFAULT 'pending' CHECK(status IN (
        'pending', 'approved', 'rejected', 'void'
    )),
    need_review BOOLEAN DEFAULT FALSE,
    reviewed_by TEXT,
    reviewed_at TIMESTAMP,
    created_by TEXT DEFAULT 'AI_AGENT',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ③ 凭证明细
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS journal_entry_lines (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    journal_entry_id INTEGER NOT NULL REFERENCES journal_entries(id),
    account_code TEXT NOT NULL REFERENCES chart_of_accounts(code),
    debit DECIMAL(18,2) DEFAULT 0,
    credit DECIMAL(18,2) DEFAULT 0,
    description TEXT,
    CHECK ((debit > 0 AND credit = 0) OR (credit > 0 AND debit = 0))
);

-- ═══════════════════════════════════════════
-- ④ 银行流水
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS bank_transactions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    bank_account TEXT NOT NULL,
    trans_date DATE NOT NULL,
    description TEXT,
    debit DECIMAL(18,2) DEFAULT 0,
    credit DECIMAL(18,2) DEFAULT 0,
    balance DECIMAL(18,2),
    matched_entry_id INTEGER REFERENCES journal_entries(id),
    is_matched BOOLEAN DEFAULT FALSE,
    import_source TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑤ 发票管理
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS invoices (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    invoice_no TEXT NOT NULL,
    invoice_type TEXT CHECK(invoice_type IN ('sales', 'purchase', 'expense')),
    direction TEXT CHECK(direction IN ('receivable', 'payable')),
    party_name TEXT NOT NULL,
    party_tax_id TEXT,
    amount DECIMAL(18,2) NOT NULL,
    tax_amount DECIMAL(18,2) DEFAULT 0,
    total_amount DECIMAL(18,2) NOT NULL,
    tax_rate DECIMAL(5,2),
    issue_date DATE,
    due_date DATE,
    status TEXT DEFAULT 'unpaid' CHECK(status IN (
        'unpaid', 'partial', 'paid', 'overdue', 'void'
    )),
    project_id INTEGER REFERENCES projects(id),
    related_entry_id INTEGER REFERENCES journal_entries(id),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑥ 税务记录
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS tax_records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tax_type TEXT NOT NULL,
    period TEXT NOT NULL,
    taxable_amount DECIMAL(18,2),
    tax_rate DECIMAL(5,2),
    tax_due DECIMAL(18,2),
    preferential_amount DECIMAL(18,2) DEFAULT 0,
    actual_payable DECIMAL(18,2),
    paid_amount DECIMAL(18,2) DEFAULT 0,
    filing_status TEXT DEFAULT 'pending' CHECK(filing_status IN (
        'pending', 'filed', 'paid', 'late'
    )),
    deadline DATE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑦ 预算管理
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS budgets (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    period TEXT NOT NULL,
    category TEXT NOT NULL,
    budget_amount DECIMAL(18,2) NOT NULL,
    actual_amount DECIMAL(18,2) DEFAULT 0,
    project_id INTEGER REFERENCES projects(id),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑧ 项目主表
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS projects (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    project_code TEXT UNIQUE NOT NULL,
    project_name TEXT NOT NULL,
    status TEXT CHECK(status IN (
        'prospecting', 'bidding', 'won', 'ongoing',
        'paused', 'completed', 'cancelled'
    )),
    stage TEXT,
    start_date DATE,
    end_date DATE,
    sales_person TEXT,
    project_manager TEXT,
    budget_revenue DECIMAL(18,2),
    budget_cost DECIMAL(18,2),
    budget_gross_margin DECIMAL(5,2),
    actual_revenue DECIMAL(18,2) DEFAULT 0,
    actual_cost DECIMAL(18,2) DEFAULT 0,
    actual_gross_margin DECIMAL(5,2),
    expected_payment_terms TEXT,
    received_amount DECIMAL(18,2) DEFAULT 0,
    payable_amount DECIMAL(18,2) DEFAULT 0,
    risk_level TEXT CHECK(risk_level IN ('low', 'medium', 'high')),
    risk_notes TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑨ 项目成本明细
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS project_costs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    project_id INTEGER NOT NULL REFERENCES projects(id),
    cost_type TEXT NOT NULL CHECK(cost_type IN (
        '人力工时', '外部采购', '差旅交通',
        '外包服务', '硬件设备', '软件许可',
        '办公分摊', '其他'
    )),
    amount DECIMAL(18,2) NOT NULL,
    description TEXT,
    is_direct BOOLEAN DEFAULT TRUE,
    related_journal_id INTEGER REFERENCES journal_entries(id),
    incurred_date DATE NOT NULL,
    paid BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑩ 项目收入明细
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS project_revenues (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    project_id INTEGER NOT NULL REFERENCES projects(id),
    milestone TEXT,
    amount DECIMAL(18,2) NOT NULL,
    invoice_no TEXT,
    received_date DATE,
    expected_date DATE,
    related_journal_id INTEGER REFERENCES journal_entries(id),
    status TEXT CHECK(status IN ('pending', 'received', 'overdue')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑪ 项目利润快照
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS project_profit_snapshots (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    project_id INTEGER NOT NULL REFERENCES projects(id),
    snapshot_date DATE NOT NULL,
    cumulative_revenue DECIMAL(18,2),
    cumulative_cost DECIMAL(18,2),
    cumulative_gross_profit DECIMAL(18,2),
    gross_margin_pct DECIMAL(5,2),
    cost_overrun_pct DECIMAL(5,2),
    ev_earned_value DECIMAL(18,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑫ 现金流预测
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS cash_flow_forecasts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    forecast_date DATE NOT NULL,
    expected_inflow DECIMAL(18,2),
    expected_outflow DECIMAL(18,2),
    net_cashflow DECIMAL(18,2),
    running_balance DECIMAL(18,2),
    confidence_level TEXT CHECK(confidence_level IN ('high', 'medium', 'low')),
    assumptions TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑬ 决策分析记录
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS decision_analyses (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    decision_type TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    requested_by TEXT,
    requested_at TIMESTAMP,
    financial_impact TEXT,
    scenarios TEXT,
    sensitivity_analysis TEXT,
    risk_factors TEXT,
    recommendation TEXT,
    risk_level TEXT,
    decision_made TEXT,
    decided_at TIMESTAMP,
    follow_up_status TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑭ 决策方案详情
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS decision_scenarios (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    decision_id INTEGER NOT NULL REFERENCES decision_analyses(id),
    scenario_name TEXT NOT NULL,
    assumption_json TEXT,
    npv DECIMAL(18,2),
    irr DECIMAL(5,2),
    payback_months INTEGER,
    profit_impact DECIMAL(18,2),
    cashflow_impact DECIMAL(18,2),
    tax_impact DECIMAL(18,2),
    risk_score DECIMAL(5,2),
    probability DECIMAL(5,2),
    pros TEXT,
    cons TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑮ Agent 长期记忆
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS agent_memory (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    key TEXT NOT NULL UNIQUE,
    value TEXT NOT NULL,
    version INTEGER DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- ⑯ 审计日志
-- ═══════════════════════════════════════════
CREATE TABLE IF NOT EXISTS audit_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    action TEXT NOT NULL,
    entity_type TEXT NOT NULL,
    entity_id INTEGER,
    old_value TEXT,
    new_value TEXT,
    performed_by TEXT DEFAULT 'AI_AGENT',
    user_approved BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
-- 索引
-- ═══════════════════════════════════════════
CREATE INDEX IF NOT EXISTS idx_journal_date ON journal_entries(entry_date);
CREATE INDEX IF NOT EXISTS idx_journal_status ON journal_entries(status);
CREATE INDEX IF NOT EXISTS idx_jel_entry ON journal_entry_lines(journal_entry_id);
CREATE INDEX IF NOT EXISTS idx_jel_account ON journal_entry_lines(account_code);
CREATE INDEX IF NOT EXISTS idx_invoices_party ON invoices(party_name);
CREATE INDEX IF NOT EXISTS idx_invoices_status ON invoices(status);
CREATE INDEX IF NOT EXISTS idx_invoices_project ON invoices(project_id);
CREATE INDEX IF NOT EXISTS idx_tax_period ON tax_records(tax_type, period);
CREATE INDEX IF NOT EXISTS idx_audit_entity ON audit_log(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_audit_time ON audit_log(created_at);
CREATE INDEX IF NOT EXISTS idx_bank_matched ON bank_transactions(is_matched);
CREATE INDEX IF NOT EXISTS idx_bank_date ON bank_transactions(trans_date);
CREATE INDEX IF NOT EXISTS idx_project_costs_project ON project_costs(project_id);
CREATE INDEX IF NOT EXISTS idx_project_revenues_project ON project_revenues(project_id);
CREATE INDEX IF NOT EXISTS idx_decision_requested ON decision_analyses(requested_at);
