-- ============================================
-- 标准会计科目数据（初创公司版）
-- INSERT OR IGNORE 保证幂等
-- ============================================

-- 资产类
INSERT OR IGNORE INTO chart_of_accounts (code, name, type, normal_balance, description) VALUES
('1001', '库存现金', 'asset', 'debit', '企业库存现金'),
('1002', '银行存款', 'asset', 'debit', '企业银行存款'),
('1012', '其他货币资金', 'asset', 'debit', '微信/支付宝/汇票保证金等'),
('1101', '交易性金融资产', 'asset', 'debit', '短期投资'),
('1121', '应收票据', 'asset', 'debit', '商业汇票'),
('1122', '应收账款', 'asset', 'debit', '客户欠款'),
('1123', '预付账款', 'asset', 'debit', '预付供应商货款/服务费'),
('1221', '其他应收款', 'asset', 'debit', '员工借款/押金/保证金'),
('1231', '坏账准备', 'asset', 'debit', '应收账款减值准备（备抵科目）'),
('1403', '原材料', 'asset', 'debit', '库存材料'),
('1405', '库存商品', 'asset', 'debit', '库存商品/产品'),
('1601', '固定资产', 'asset', 'debit', '设备/电脑/车辆等'),
('1602', '累计折旧', 'asset', 'debit', '固定资产累计折旧（备抵科目）'),
('1701', '无形资产', 'asset', 'debit', '专利/软件/商标权'),
('1702', '累计摊销', 'asset', 'debit', '无形资产累计摊销（备抵科目）'),
('1801', '长期待摊费用', 'asset', 'debit', '装修费/大额预付租金等'),
('1901', '待处理财产损溢', 'asset', 'debit', '盘点待处理');

-- 负债类
INSERT OR IGNORE INTO chart_of_accounts (code, name, type, normal_balance, description) VALUES
('2001', '短期借款', 'liability', 'credit', '短期银行贷款'),
('2101', '交易性金融负债', 'liability', 'credit', ''),
('2201', '应付票据', 'liability', 'credit', '商业承兑汇票'),
('2202', '应付账款', 'liability', 'credit', '应付供应商款项'),
('2203', '预收账款', 'liability', 'credit', '预收客户款项'),
('2211', '应付职工薪酬', 'liability', 'credit', '工资/奖金/社保/公积金'),
('2221', '应交税费', 'liability', 'credit', '应交增值税/所得税/附加税等'),
('2241', '其他应付款', 'liability', 'credit', '押金/暂收款等'),
('2401', '递延收益', 'liability', 'credit', '政府补助递延'),
('2501', '长期借款', 'liability', 'credit', '一年以上银行贷款'),
('2502', '应付债券', 'liability', 'credit', '');

-- 权益类
INSERT OR IGNORE INTO chart_of_accounts (code, name, type, normal_balance, description) VALUES
('4001', '实收资本', 'equity', 'credit', '股东实缴注册资本'),
('4002', '资本公积', 'equity', 'credit', '股本溢价等'),
('4101', '盈余公积', 'equity', 'credit', '法定盈余公积/任意盈余公积'),
('4103', '本年利润', 'equity', 'credit', '当期损益汇总，年末结转'),
('4104', '利润分配', 'equity', 'credit', '含未分配利润明细');

-- 成本类
INSERT OR IGNORE INTO chart_of_accounts (code, name, type, normal_balance, description) VALUES
('5001', '生产成本', 'expense', 'debit', '产品生产成本'),
('5101', '制造费用', 'expense', 'debit', '间接生产费用');

-- 损益类-收入
INSERT OR IGNORE INTO chart_of_accounts (code, name, type, normal_balance, description) VALUES
('6001', '主营业务收入', 'revenue', 'credit', '核心业务收入'),
('6051', '其他业务收入', 'revenue', 'credit', '非主营业务收入'),
('6111', '投资收益', 'revenue', 'credit', '投资损益'),
('6301', '营业外收入', 'revenue', 'credit', '非经常性收入');

-- 损益类-费用
INSERT OR IGNORE INTO chart_of_accounts (code, name, type, normal_balance, description) VALUES
('6401', '主营业务成本', 'expense', 'debit', '核心业务成本'),
('6402', '其他业务成本', 'expense', 'debit', '非主营业务成本'),
('6403', '税金及附加', 'expense', 'debit', '消费税/城建税/教育费附加等'),
('6601', '销售费用', 'expense', 'debit', '市场推广/广告/销售薪酬/差旅'),
('6602', '管理费用', 'expense', 'debit', '行政/办公/租金/折旧/审计/法务'),
('6603', '财务费用', 'expense', 'debit', '利息支出/汇兑损益/手续费'),
('6701', '资产减值损失', 'expense', 'debit', '减值准备计提'),
('6711', '营业外支出', 'expense', 'debit', '捐赠/罚款/非正常损失'),
('6801', '所得税费用', 'expense', 'debit', '当期所得税+递延所得税');
