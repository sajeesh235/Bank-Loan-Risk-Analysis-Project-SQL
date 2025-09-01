-- Bank Loan Risk Analysis - Exploratory Data Analysis Queries
-- This file contains basic exploratory queries to understand loan patterns

-- ==============================================
-- 1. LOAN APPROVAL VS REJECTION ANALYSIS
-- ==============================================

-- Overall loan status distribution
SELECT 
    loan_status,
    COUNT(*) as loan_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as percentage
FROM loans
WHERE loan_status IS NOT NULL
GROUP BY loan_status
ORDER BY loan_count DESC;

-- Simplified approval vs rejection (considering 'Good' as approved, 'Default' as rejected)
SELECT 
    CASE 
        WHEN loan_status = 'Good' THEN 'Approved/Good'
        WHEN loan_status = 'Default' THEN 'Rejected/Default'
        ELSE 'Other'
    END as loan_outcome,
    COUNT(*) as loan_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as percentage,
    ROUND(SUM(loan_amount) / 1000000, 2) as total_amount_millions
FROM loans
WHERE loan_status IS NOT NULL
GROUP BY 
    CASE 
        WHEN loan_status = 'Good' THEN 'Approved/Good'
        WHEN loan_status = 'Default' THEN 'Rejected/Default'
        ELSE 'Other'
    END
ORDER BY loan_count DESC;

-- ==============================================
-- 2. AVERAGE LOAN AMOUNT BY INCOME GROUP
-- ==============================================

-- Create income groups and analyze loan amounts
SELECT 
    CASE 
        WHEN annual_income < 30000 THEN 'Low Income (<$30K)'
        WHEN annual_income BETWEEN 30000 AND 60000 THEN 'Medium Income ($30K-$60K)'
        WHEN annual_income BETWEEN 60000 AND 100000 THEN 'High Income ($60K-$100K)'
        WHEN annual_income BETWEEN 100000 AND 150000 THEN 'Very High Income ($100K-$150K)'
        ELSE 'Ultra High Income (>$150K)'
    END as income_group,
    COUNT(*) as loan_count,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount,
    ROUND(MIN(loan_amount), 2) as min_loan_amount,
    ROUND(MAX(loan_amount), 2) as max_loan_amount,
    ROUND(AVG(annual_income), 2) as avg_annual_income,
    ROUND(AVG(loan_amount / annual_income) * 100, 2) as avg_loan_to_income_ratio
FROM loans
WHERE annual_income IS NOT NULL 
    AND annual_income > 0 
    AND loan_amount IS NOT NULL
GROUP BY 
    CASE 
        WHEN annual_income < 30000 THEN 'Low Income (<$30K)'
        WHEN annual_income BETWEEN 30000 AND 60000 THEN 'Medium Income ($30K-$60K)'
        WHEN annual_income BETWEEN 60000 AND 100000 THEN 'High Income ($60K-$100K)'
        WHEN annual_income BETWEEN 100000 AND 150000 THEN 'Very High Income ($100K-$150K)'
        ELSE 'Ultra High Income (>$150K)'
    END
ORDER BY 
    CASE 
        WHEN annual_income < 30000 THEN 1
        WHEN annual_income BETWEEN 30000 AND 60000 THEN 2
        WHEN annual_income BETWEEN 60000 AND 100000 THEN 3
        WHEN annual_income BETWEEN 100000 AND 150000 THEN 4
        ELSE 5
    END;

-- ==============================================
-- 3. LOAN DEFAULT RATES BY CREDIT SCORE RANGE
-- ==============================================

-- Default rates by FICO score ranges
SELECT 
    CASE 
        WHEN fico_range_low < 580 THEN 'Poor Credit (<580)'
        WHEN fico_range_low BETWEEN 580 AND 669 THEN 'Fair Credit (580-669)'
        WHEN fico_range_low BETWEEN 670 AND 739 THEN 'Good Credit (670-739)'
        WHEN fico_range_low BETWEEN 740 AND 799 THEN 'Very Good Credit (740-799)'
        WHEN fico_range_low >= 800 THEN 'Excellent Credit (800+)'
        ELSE 'Unknown'
    END as credit_score_range,
    COUNT(*) as total_loans,
    SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) as defaulted_loans,
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as default_rate_percentage,
    ROUND(AVG(fico_range_low), 0) as avg_fico_score,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount
FROM loans
WHERE fico_range_low IS NOT NULL 
    AND loan_status IS NOT NULL
GROUP BY 
    CASE 
        WHEN fico_range_low < 580 THEN 'Poor Credit (<580)'
        WHEN fico_range_low BETWEEN 580 AND 669 THEN 'Fair Credit (580-669)'
        WHEN fico_range_low BETWEEN 670 AND 739 THEN 'Good Credit (670-739)'
        WHEN fico_range_low BETWEEN 740 AND 799 THEN 'Very Good Credit (740-799)'
        WHEN fico_range_low >= 800 THEN 'Excellent Credit (800+)'
        ELSE 'Unknown'
    END
ORDER BY 
    CASE 
        WHEN fico_range_low < 580 THEN 1
        WHEN fico_range_low BETWEEN 580 AND 669 THEN 2
        WHEN fico_range_low BETWEEN 670 AND 739 THEN 3
        WHEN fico_range_low BETWEEN 740 AND 799 THEN 4
        WHEN fico_range_low >= 800 THEN 5
        ELSE 6
    END;

-- ==============================================
-- 4. DEFAULT RATE BY EMPLOYMENT LENGTH
-- ==============================================

-- Default rates by employment length
SELECT 
    COALESCE(employment_length, 'Unknown') as employment_length,
    COUNT(*) as total_loans,
    SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) as defaulted_loans,
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as default_rate_percentage,
    ROUND(AVG(annual_income), 2) as avg_annual_income,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount,
    ROUND(AVG(fico_range_low), 0) as avg_fico_score
FROM loans
WHERE loan_status IS NOT NULL
GROUP BY employment_length
ORDER BY 
    CASE employment_length
        WHEN '< 1 year' THEN 1
        WHEN '1 year' THEN 2
        WHEN '2 years' THEN 3
        WHEN '3 years' THEN 4
        WHEN '4 years' THEN 5
        WHEN '5 years' THEN 6
        WHEN '6 years' THEN 7
        WHEN '7 years' THEN 8
        WHEN '8 years' THEN 9
        WHEN '9 years' THEN 10
        WHEN '10+ years' THEN 11
        ELSE 12
    END;

-- ==============================================
-- 5. ADDITIONAL EXPLORATORY QUERIES
-- ==============================================

-- Loan purpose analysis
SELECT 
    purpose,
    COUNT(*) as loan_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as percentage,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount,
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as default_rate
FROM loans
WHERE purpose IS NOT NULL AND loan_status IS NOT NULL
GROUP BY purpose
ORDER BY loan_count DESC;

-- Grade distribution and default rates
SELECT 
    grade,
    COUNT(*) as loan_count,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount,
    ROUND(AVG(interest_rate), 2) as avg_interest_rate,
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as default_rate,
    ROUND(AVG(fico_range_low), 0) as avg_fico_score
FROM loans
WHERE grade IS NOT NULL AND loan_status IS NOT NULL
GROUP BY grade
ORDER BY grade;

-- Debt-to-income ratio analysis
SELECT 
    CASE 
        WHEN dti_ratio < 10 THEN 'Very Low DTI (<10%)'
        WHEN dti_ratio BETWEEN 10 AND 20 THEN 'Low DTI (10-20%)'
        WHEN dti_ratio BETWEEN 20 AND 30 THEN 'Medium DTI (20-30%)'
        WHEN dti_ratio BETWEEN 30 AND 40 THEN 'High DTI (30-40%)'
        WHEN dti_ratio > 40 THEN 'Very High DTI (>40%)'
        ELSE 'Unknown'
    END as dti_category,
    COUNT(*) as loan_count,
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as default_rate,
    ROUND(AVG(annual_income), 2) as avg_annual_income,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount
FROM loans
WHERE dti_ratio IS NOT NULL AND loan_status IS NOT NULL
GROUP BY 
    CASE 
        WHEN dti_ratio < 10 THEN 'Very Low DTI (<10%)'
        WHEN dti_ratio BETWEEN 10 AND 20 THEN 'Low DTI (10-20%)'
        WHEN dti_ratio BETWEEN 20 AND 30 THEN 'Medium DTI (20-30%)'
        WHEN dti_ratio BETWEEN 30 AND 40 THEN 'High DTI (30-40%)'
        WHEN dti_ratio > 40 THEN 'Very High DTI (>40%)'
        ELSE 'Unknown'
    END
ORDER BY 
    CASE 
        WHEN dti_ratio < 10 THEN 1
        WHEN dti_ratio BETWEEN 10 AND 20 THEN 2
        WHEN dti_ratio BETWEEN 20 AND 30 THEN 3
        WHEN dti_ratio BETWEEN 30 AND 40 THEN 4
        WHEN dti_ratio > 40 THEN 5
        ELSE 6
    END;

-- Home ownership vs default rates
SELECT 
    home_ownership,
    COUNT(*) as loan_count,
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as default_rate,
    ROUND(AVG(annual_income), 2) as avg_annual_income,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount
FROM loans
WHERE home_ownership IS NOT NULL AND loan_status IS NOT NULL
GROUP BY home_ownership
ORDER BY default_rate DESC;

-- ==============================================
-- 6. SUMMARY STATISTICS
-- ==============================================

-- Overall portfolio summary
SELECT 
    'Portfolio Summary' as metric,
    COUNT(*) as total_loans,
    ROUND(SUM(loan_amount) / 1000000, 2) as total_loan_amount_millions,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount,
    ROUND(AVG(annual_income), 2) as avg_annual_income,
    ROUND(AVG(fico_range_low), 0) as avg_fico_score,
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as overall_default_rate
FROM loans
WHERE loan_status IS NOT NULL;
