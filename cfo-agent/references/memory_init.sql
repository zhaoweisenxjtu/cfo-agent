-- ============================================
-- Agent 记忆系统初始化数据
-- INSERT OR IGNORE 保证幂等
-- ============================================

-- 公司信息（占位，需用户补充）
INSERT OR IGNORE INTO agent_memory (key, value) VALUES ('company_info', '{
  "name": "请填写公司名称",
  "tax_id": "请填写统一社会信用代码",
  "taxpayer_type": "小规模纳税人",
  "industry": "请填写所属行业",
  "bank_accounts": [
    {
      "bank": "请填写开户行",
      "account_no": "请填写账号",
      "balance": 0
    }
  ],
  "registered_capital": 0,
  "setup_date": "请填写成立日期"
}');

-- 税务节点
INSERT OR IGNORE INTO agent_memory (key, value) VALUES ('tax_deadlines', '[
  {"type":"增值税","frequency":"quarterly","deadline_day":15,"deadline_month_after":1},
  {"type":"企业所得税","frequency":"annual","deadline":"次年5月31日"},
  {"type":"个人所得税","frequency":"monthly","deadline_day":15},
  {"type":"附加税","frequency":"quarterly","deadline_day":15,"deadline_month_after":1},
  {"type":"印花税","frequency":"yearly","deadline":"次年12月31日"}
]');

-- 默认预警阈值
INSERT OR IGNORE INTO agent_memory (key, value) VALUES ('risk_thresholds', '{
  "cash_safety_months": 3,
  "cost_overrun_warning_pct": 15,
  "receivable_overdue_warning_days": 60,
  "gross_margin_warning_pct": 10,
  "large_transaction_threshold": 50000
}');

-- 默认预算（启动用，用户需修正）
INSERT OR IGNORE INTO agent_memory (key, value) VALUES ('monthly_budget_defaults', '{
  "固定支出": 0,
  "人力成本": 0,
  "办公费用": 0,
  "研发费用": 0,
  "市场费用": 0
}');
