-- Bank Loan Risk Analysis - Data Loading Queries
-- These queries help load and prepare data from CSV files

-- ==============================================
-- DATA LOADING QUERIES
-- ==============================================

-- 1. Load data from CSV file (MySQL/MariaDB syntax)
-- Adjust the file path and delimiter as needed
LOAD DATA INFILE 'path/to/your/accepted_2007_to_2018Q4.csv'
INTO TABLE loans
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    @id, @loan_amnt, @funded_amnt, @funded_amnt_inv, @term, @int_rate, @installment,
    @grade, @sub_grade, @emp_length, @home_ownership, @annual_inc, @verification_status,
    @issue_d, @loan_status, @purpose, @title, @zip_code, @addr_state, @dti,
    @delinq_2yrs, @earliest_cr_line, @fico_range_low, @fico_range_high, @inq_last_6mths,
    @mths_since_last_delinq, @mths_since_last_record, @open_acc, @pub_rec,
    @revol_bal, @revol_util, @total_acc, @initial_list_status, @out_prncp,
    @out_prncp_inv, @total_pymnt, @total_pymnt_inv, @total_rec_prncp,
    @total_rec_int, @total_rec_late_fee, @recoveries, @collection_recovery_fee,
    @last_pymnt_d, @last_pymnt_amnt, @next_pymnt_d, @last_credit_pull_d,
    @last_fico_range_high, @last_fico_range_low, @collections_12_mths_ex_med,
    @mths_since_last_major_derog, @policy_code, @application_type, @annual_inc_joint,
    @dti_joint, @verification_status_joint, @acc_now_delinq, @tot_coll_amt,
    @tot_cur_bal, @open_acc_6m, @open_act_il, @open_il_12m, @open_il_24m,
    @mths_since_rcnt_il, @total_bal_il, @il_util, @open_rv_12m, @open_rv_24m,
    @max_bal_bc, @all_util, @total_rev_hi_lim, @inq_fi, @total_cu_tl,
    @inq_last_12m, @acc_open_past_24mths, @avg_cur_bal, @bc_open_to_buy,
    @bc_util, @chargeoff_within_12_mths, @delinq_amnt, @mo_sin_old_il_acct,
    @mo_sin_old_rev_tl_op, @mo_sin_rcnt_rev_tl_op, @mo_sin_rcnt_tl,
    @mort_acc, @mths_since_recent_bc, @mths_since_recent_bc_dlq,
    @mths_since_recent_inq, @mths_since_recent_revol_delinq, @num_accts_ever_120_pd,
    @num_actv_bc_tl, @num_actv_rev_tl, @num_bc_sats, @num_bc_tl, @num_il_tl,
    @num_op_rev_tl, @num_rev_accts, @num_rev_tl_bal_gt_0, @num_sats, @num_tl_120dpd_2m,
    @num_tl_30dpd, @num_tl_90g_dpd_24m, @num_tl_op_past_12m, @pct_tl_nvr_dlq,
    @percent_bc_gt_75, @pub_rec_bankruptcies, @tax_liens, @tot_hi_cred_lim,
    @total_bal_ex_mort, @total_bc_limit, @total_il_high_credit_limit, @revol_bal_joint,
    @sec_app_fico_range_low, @sec_app_fico_range_high, @sec_app_earliest_cr_line,
    @sec_app_inq_last_6mths, @sec_app_mort_acc, @sec_app_open_acc, @sec_app_revol_util,
    @sec_app_open_act_il, @sec_app_num_rev_accts, @sec_app_chargeoff_within_12_mths,
    @sec_app_collections_12_mths_ex_med, @sec_app_mths_since_last_major_derog,
    @hardship_flag, @hardship_type, @hardship_reason, @hardship_status,
    @deferral_term, @hardship_amount, @hardship_start_date, @hardship_end_date,
    @payment_plan_start_date, @hardship_length, @hardship_dpd, @hardship_loan_status,
    @orig_projected_additional_accrued_interest, @hardship_payoff_balance_amount,
    @hardship_last_payment_amount, @disbursement_method, @debt_settlement_flag,
    @debt_settlement_flag_date, @settlement_status, @settlement_date,
    @settlement_amount, @settlement_percentage, @settlement_term
)
SET 
    loan_id = @id,
    loan_amount = @loan_amnt,
    funded_amount = @funded_amnt,
    term_months = CASE 
        WHEN @term LIKE '%36%' THEN 36
        WHEN @term LIKE '%60%' THEN 60
        ELSE NULL
    END,
    interest_rate = CAST(REPLACE(@int_rate, '%', '') AS DECIMAL(5,2)),
    installment = @installment,
    grade = @grade,
    sub_grade = @sub_grade,
    employment_length = @emp_length,
    home_ownership = @home_ownership,
    annual_income = @annual_inc,
    verification_status = @verification_status,
    issue_date = STR_TO_DATE(@issue_d, '%b-%Y'),
    loan_status = @loan_status,
    purpose = @purpose,
    addr_state = @addr_state,
    dti_ratio = @dti,
    fico_range_low = @fico_range_low,
    fico_range_high = @fico_range_high,
    open_accounts = @open_acc,
    total_accounts = @total_acc,
    revol_bal = @revol_bal,
    revol_util = @revol_util,
    inq_last_6mths = @inq_last_6mths,
    delinq_2yrs = @delinq_2yrs,
    earliest_credit_line = STR_TO_DATE(@earliest_cr_line, '%b-%Y'),
    pub_rec = @pub_rec,
    last_payment_date = STR_TO_DATE(@last_pymnt_d, '%b-%Y'),
    last_payment_amount = @last_pymnt_amnt,
    next_payment_date = STR_TO_DATE(@next_pymnt_d, '%b-%Y'),
    last_credit_pull_date = STR_TO_DATE(@last_credit_pull_d, '%b-%Y'),
    collections_12_mths_ex_med = @collections_12_mths_ex_med,
    mths_since_last_major_derog = @mths_since_last_major_derog,
    application_type = @application_type;

-- ==============================================
-- DATA VALIDATION QUERIES
-- ==============================================

-- Check data loading results
SELECT 
    COUNT(*) as total_records,
    COUNT(DISTINCT loan_id) as unique_loans,
    MIN(issue_date) as earliest_loan,
    MAX(issue_date) as latest_loan,
    AVG(loan_amount) as avg_loan_amount,
    AVG(annual_income) as avg_annual_income
FROM loans;

-- Check for missing values in key fields
SELECT 
    'loan_amount' as field_name,
    COUNT(*) - COUNT(loan_amount) as missing_count,
    ROUND((COUNT(*) - COUNT(loan_amount)) * 100.0 / COUNT(*), 2) as missing_percentage
FROM loans
UNION ALL
SELECT 
    'annual_income' as field_name,
    COUNT(*) - COUNT(annual_income) as missing_count,
    ROUND((COUNT(*) - COUNT(annual_income)) * 100.0 / COUNT(*), 2) as missing_percentage
FROM loans
UNION ALL
SELECT 
    'fico_range_low' as field_name,
    COUNT(*) - COUNT(fico_range_low) as missing_count,
    ROUND((COUNT(*) - COUNT(fico_range_low)) * 100.0 / COUNT(*), 2) as missing_percentage
FROM loans
UNION ALL
SELECT 
    'loan_status' as field_name,
    COUNT(*) - COUNT(loan_status) as missing_count,
    ROUND((COUNT(*) - COUNT(loan_status)) * 100.0 / COUNT(*), 2) as missing_percentage
FROM loans;

-- ==============================================
-- DATA CLEANING QUERIES
-- ==============================================

-- Update loan status to standardize values
UPDATE loans 
SET loan_status = CASE 
    WHEN loan_status IN ('Charged Off', 'Default') THEN 'Default'
    WHEN loan_status IN ('Fully Paid', 'Current') THEN 'Good'
    WHEN loan_status IN ('Late (31-120 days)', 'Late (16-30 days)') THEN 'Late'
    ELSE loan_status
END
WHERE loan_status IS NOT NULL;

-- Clean employment length data
UPDATE loans 
SET employment_length = CASE 
    WHEN employment_length = 'n/a' THEN NULL
    WHEN employment_length = '< 1 year' THEN '< 1 year'
    WHEN employment_length = '1 year' THEN '1 year'
    WHEN employment_length = '2 years' THEN '2 years'
    WHEN employment_length = '3 years' THEN '3 years'
    WHEN employment_length = '4 years' THEN '4 years'
    WHEN employment_length = '5 years' THEN '5 years'
    WHEN employment_length = '6 years' THEN '6 years'
    WHEN employment_length = '7 years' THEN '7 years'
    WHEN employment_length = '8 years' THEN '8 years'
    WHEN employment_length = '9 years' THEN '9 years'
    WHEN employment_length = '10+ years' THEN '10+ years'
    ELSE employment_length
END
WHERE employment_length IS NOT NULL;

-- ==============================================
-- SAMPLE DATA INSERTION (for testing without full dataset)
-- ==============================================

-- Insert sample data for testing (uncomment if needed)
/*
INSERT INTO loans (loan_id, loan_amount, annual_income, fico_range_low, fico_range_high, 
                   employment_length, loan_status, purpose, grade, dti_ratio, revol_util, 
                   delinq_2yrs, issue_date) VALUES
('LP001001', 5000.00, 45000.00, 720, 724, '5 years', 'Good', 'debt_consolidation', 'B', 15.5, 25.3, 0, '2015-01-01'),
('LP001002', 15000.00, 75000.00, 680, 684, '3 years', 'Good', 'home_improvement', 'C', 22.1, 45.2, 1, '2015-01-15'),
('LP001003', 8000.00, 35000.00, 650, 654, '2 years', 'Default', 'credit_card', 'D', 28.5, 65.8, 2, '2015-02-01'),
('LP001004', 25000.00, 95000.00, 750, 754, '8 years', 'Good', 'house', 'A', 18.2, 15.6, 0, '2015-02-15'),
('LP001005', 12000.00, 55000.00, 620, 624, '1 year', 'Default', 'debt_consolidation', 'E', 35.2, 78.9, 3, '2015-03-01');
*/

-- ==============================================
-- UPDATE SUMMARY STATISTICS
-- ==============================================

-- Update summary statistics table
UPDATE loan_summary_stats 
SET stat_value = (SELECT COUNT(*) FROM loans)
WHERE stat_name = 'total_loans';

UPDATE loan_summary_stats 
SET stat_value = (SELECT SUM(loan_amount) FROM loans)
WHERE stat_name = 'total_loan_amount';

UPDATE loan_summary_stats 
SET stat_value = (SELECT AVG(loan_amount) FROM loans)
WHERE stat_name = 'avg_loan_amount';

UPDATE loan_summary_stats 
SET stat_value = (SELECT AVG(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100 FROM loans)
WHERE stat_name = 'default_rate';

UPDATE loan_summary_stats 
SET stat_value = (SELECT AVG(fico_range_low) FROM loans WHERE fico_range_low IS NOT NULL)
WHERE stat_name = 'avg_credit_score';

-- Display final summary
SELECT * FROM loan_summary_stats;
