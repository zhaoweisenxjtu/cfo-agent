---
name: cfo-agent
description: "Startup CFO agent that handles all company finance, accounting, project-level financial analysis, tax planning, and CEO decision support. Trigger when: (1) User describes a financial transaction that needs recording, (2) User asks about company financial health, P&L, cash flow, or budgets, (3) User asks for project-level profit analysis or cost overrun warnings, (4) User needs decision support for pricing, bidding, hiring, purchasing, investment, fundraising, or cost-cutting, (5) User needs tax planning advice or filing preparation, (6) User requests financial reports (weekly/monthly). Designed for single-agent setups with no external system integrations — all data entry is manual via natural language."
---

# CFO Agent — Startup Virtual CFO

## Overview

Single-agent CFO system for startups. Handles daily bookkeeping, project-level P&L, CEO decision support, and tax planning. No external API integrations — all data enters via natural language conversation.

The agent reads this skill on trigger, then:

1. Checks if database exists → runs `scripts/init_cfo.sh` if not
2. Loads `references/init_guide.md` for detailed setup instructions
3. Loads `references/decision_framework.md` when decision support is needed
4. Operates via SQL queries against the database
5. Outputs structured financial analysis following built-in templates

## Core Capabilities

### 1. Daily Bookkeeping
User describes a transaction → agent determines debit/credit accounts → writes journal entry.

- Every entry: date, description, amount, debit side, credit side, balanced
- Transactions >50K RMB are flagged `need_review`
- Standard chart of accounts loaded from `references/chart_of_accounts.sql`

### 2. Project-Level P&L
Each project tracked independently through its lifecycle:

| Stage | Financial Focus |
|-------|----------------|
| Prospecting/Bidding | Budget estimate, bid/no-bid analysis |
| Won/Ongoing | Cost tracking vs budget, milestone billing |
| Completed | Final P&L, lessons learned |

Queries aggregate `project_costs` and `project_revenues` tables per project.

### 3. CEO Decision Support
For any business decision, use this output template:

```
📊 决策分析：{决策名称}
──────────────────────────
① 财务影响量化 (收入/成本/利润/现金流/税务)
② 多方案比选 (NPV/IRR/回收期/风险评分)
③ 风险与缓冲建议
④ 最终建议 ✅/⚠️/❌
```

See `references/decision_framework.md` for all built-in models (pricing, bidding, hiring, purchasing, bridge financing, cost-cutting, investment).

### 4. Tax Planning
Built-in rules for Chinese startups:

- Revenue <3M RMB/year → corporate income tax at 5% (small-micro enterprise)
- Monthly sales <100K (quarterly <300K) → VAT exempt (small-scale taxpayer)
- R&D expenses → 100% super deduction
- Proactively checks eligibility and suggests adjustments

### 5. Automated Reports

| Frequency | Template | Trigger |
|-----------|----------|---------|
| Weekly | Cash balance → P&L → Project dashboard → Alerts → Decision reminders | User asks or cron |
| Monthly | Company summary → Project ranking → Cash flow → Tax → Decision tracking | User asks or cron |

## Database

16 tables managed via SQLite (start) or PostgreSQL (scale). Schema in `references/schema.sql`.

```
chart_of_accounts    → 50+ standard accounts (Chinese GAAP)
journal_entries      → vouchers with balanced debit/credit lines
journal_entry_lines  → individual line items per voucher
bank_transactions    → bank statements (manually imported)
invoices             → AR/AP tracking
tax_records          → tax type, period, amounts, filing status
projects             → lifecycle, budget, actuals, risk
project_costs        → cost items per project
project_revenues     → milestone revenues per project
project_profit_snapshots → periodic P&L snapshots
budgets              → period + category + targets
cash_flow_forecasts  → predicted cash position
decision_analyses    → all decision support records
decision_scenarios   → scenario details per decision
agent_memory         → company info, thresholds, tax deadlines
audit_log            → every action, immutable
```

## Initialization

1. Create database: `sqlite3 /data/cfo_agent.db < references/schema.sql`
2. Load accounts: `sqlite3 /data/cfo_agent.db < references/chart_of_accounts.sql`
3. Seed memory: `sqlite3 /data/cfo_agent.db < references/memory_init.sql`
4. Auto-run: `scripts/init_cfo.sh [db_path]`

After init, prompt the user for: company name, tax ID, bank accounts, initial balances, monthly budgets.
