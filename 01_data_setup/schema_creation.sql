-- Bank Loan Risk Analysis - Database Schema Creation
-- This script creates the necessary tables for loan risk analysis

-- Create database (uncomment if needed)
-- CREATE DATABASE bank_loan_analysis;
-- USE bank_loan_analysis;

-- Main loans table with key risk analysis fields
CREATE TABLE loans (
    loan_id VARCHAR(20) PRIMARY KEY,
    loan_amount DECIMAL(10,2) NOT NULL,
    funded_amount DECIMAL(10,2),
    term_months INT,
    interest_rate DECIMAL(5,2),
    installment DECIMAL(8,2),
    grade CHAR(1),
    sub_grade VARCHAR(3),
    employment_length VARCHAR(20),
    home_ownership VARCHAR(20),
    annual_income DECIMAL(10,2),
    verification_status VARCHAR(20),
    issue_date DATE,
    loan_status VARCHAR(20),
    purpose VARCHAR(50),
    addr_state VARCHAR(2),
    dti_ratio DECIMAL(5,2), -- Debt-to-income ratio
    fico_range_low INT,
    fico_range_high INT,
    open_accounts INT,
    total_accounts INT,
    revol_bal DECIMAL(10,2), -- Revolving balance
    revol_util DECIMAL(5,2), -- Revolving utilization
    inq_last_6mths INT, -- Inquiries in last 6 months
    delinq_2yrs INT, -- Delinquencies in last 2 years
    earliest_credit_line DATE,
    pub_rec INT, -- Public records
    last_payment_date DATE,
    last_payment_amount DECIMAL(8,2),
    next_payment_date DATE,
    last_credit_pull_date DATE,
    collections_12_mths_ex_med INT,
    mths_since_last_major_derog INT,
    application_type VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better query performance
CREATE INDEX idx_loan_status ON loans(loan_status);
CREATE INDEX idx_grade ON loans(grade);
CREATE INDEX idx_issue_date ON loans(issue_date);
CREATE INDEX idx_annual_income ON loans(annual_income);
CREATE INDEX idx_fico_low ON loans(fico_range_low);
CREATE INDEX idx_purpose ON loans(purpose);
CREATE INDEX idx_employment_length ON loans(employment_length);

-- Create a view for easier risk analysis
CREATE VIEW loan_risk_view AS
SELECT 
    loan_id,
    loan_amount,
    annual_income,
    CASE 
        WHEN annual_income < 30000 THEN 'Low Income'
        WHEN annual_income BETWEEN 30000 AND 60000 THEN 'Medium Income'
        WHEN annual_income BETWEEN 60000 AND 100000 THEN 'High Income'
        ELSE 'Very High Income'
    END AS income_group,
    CASE 
        WHEN fico_range_low < 580 THEN 'Poor Credit'
        WHEN fico_range_low BETWEEN 580 AND 669 THEN 'Fair Credit'
        WHEN fico_range_low BETWEEN 670 AND 739 THEN 'Good Credit'
        WHEN fico_range_low BETWEEN 740 AND 799 THEN 'Very Good Credit'
        ELSE 'Excellent Credit'
    END AS credit_category,
    CASE 
        WHEN employment_length IN ('< 1 year', '1 year') THEN 'New Employee'
        WHEN employment_length IN ('2 years', '3 years', '4 years') THEN 'Experienced'
        WHEN employment_length IN ('5 years', '6 years', '7 years', '8 years', '9 years') THEN 'Senior'
        ELSE 'Very Senior'
    END AS employment_category,
    loan_status,
    purpose,
    grade,
    dti_ratio,
    revol_util,
    delinq_2yrs,
    issue_date,
    YEAR(issue_date) AS issue_year,
    QUARTER(issue_date) AS issue_quarter
FROM loans
WHERE loan_status IS NOT NULL;

-- Create a summary table for quick statistics
CREATE TABLE loan_summary_stats (
    stat_name VARCHAR(50) PRIMARY KEY,
    stat_value DECIMAL(15,2),
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert initial summary statistics
INSERT INTO loan_summary_stats (stat_name, stat_value) VALUES
('total_loans', 0),
('total_loan_amount', 0),
('avg_loan_amount', 0),
('default_rate', 0),
('avg_credit_score', 0);

-- Comments for documentation
COMMENT ON TABLE loans IS 'Main table containing loan application and performance data';
COMMENT ON COLUMN loans.loan_id IS 'Unique identifier for each loan';
COMMENT ON COLUMN loans.loan_amount IS 'Original loan amount requested';
COMMENT ON COLUMN loans.annual_income IS 'Annual income of the borrower';
COMMENT ON COLUMN loans.fico_range_low IS 'Lower bound of FICO credit score range';
COMMENT ON COLUMN loans.loan_status IS 'Current status of the loan (Charged Off, Fully Paid, etc.)';
COMMENT ON COLUMN loans.grade IS 'Lending Club assigned grade (A-G)';
COMMENT ON COLUMN loans.dti_ratio IS 'Debt-to-income ratio';
COMMENT ON COLUMN loans.revol_util IS 'Revolving credit utilization percentage';
