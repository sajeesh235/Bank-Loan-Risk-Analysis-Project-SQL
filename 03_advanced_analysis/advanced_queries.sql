-- Bank Loan Risk Analysis - Advanced Analysis Queries
-- This file contains complex queries using joins, subqueries, and window functions

-- ==============================================
-- 1. TOP 5 HIGHEST RISK APPLICANT PROFILES
-- ==============================================

-- Identify highest risk profiles using multiple risk factors
WITH risk_profiles AS (
    SELECT 
        loan_id,
        loan_amount,
        annual_income,
        fico_range_low,
        employment_length,
        dti_ratio,
        revol_util,
        delinq_2yrs,
        purpose,
        grade,
        loan_status,
        -- Calculate risk score (higher = more risky)
        (CASE WHEN fico_range_low < 600 THEN 40 ELSE 0 END) +
        (CASE WHEN dti_ratio > 35 THEN 25 ELSE 0 END) +
        (CASE WHEN revol_util > 70 THEN 20 ELSE 0 END) +
        (CASE WHEN delinq_2yrs > 1 THEN 15 ELSE 0 END) +
        (CASE WHEN employment_length IN ('< 1 year', '1 year') THEN 10 ELSE 0 END) +
        (CASE WHEN loan_amount / annual_income > 0.5 THEN 10 ELSE 0 END) +
        (CASE WHEN grade IN ('E', 'F', 'G') THEN 15 ELSE 0 END) +
        (CASE WHEN purpose IN ('credit_card', 'debt_consolidation') THEN 5 ELSE 0 END)
        AS risk_score,
        -- Calculate default probability based on historical data
        CASE 
            WHEN loan_status = 'Default' THEN 1.0
            ELSE 0.0
        END as actual_default
    FROM loans
    WHERE fico_range_low IS NOT NULL 
        AND annual_income IS NOT NULL 
        AND dti_ratio IS NOT NULL
        AND loan_status IS NOT NULL
)
SELECT 
    'High Risk Profile' as profile_type,
    COUNT(*) as profile_count,
    ROUND(AVG(risk_score), 2) as avg_risk_score,
    ROUND(AVG(actual_default) * 100, 2) as actual_default_rate,
    ROUND(AVG(fico_range_low), 0) as avg_fico_score,
    ROUND(AVG(dti_ratio), 2) as avg_dti_ratio,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount,
    ROUND(AVG(annual_income), 2) as avg_annual_income
FROM risk_profiles
WHERE risk_score >= 80  -- Top 5% highest risk
ORDER BY avg_risk_score DESC
LIMIT 5;

-- Detailed breakdown of highest risk profiles
WITH risk_profiles AS (
    SELECT 
        loan_id,
        loan_amount,
        annual_income,
        fico_range_low,
        employment_length,
        dti_ratio,
        revol_util,
        delinq_2yrs,
        purpose,
        grade,
        loan_status,
        (CASE WHEN fico_range_low < 600 THEN 40 ELSE 0 END) +
        (CASE WHEN dti_ratio > 35 THEN 25 ELSE 0 END) +
        (CASE WHEN revol_util > 70 THEN 20 ELSE 0 END) +
        (CASE WHEN delinq_2yrs > 1 THEN 15 ELSE 0 END) +
        (CASE WHEN employment_length IN ('< 1 year', '1 year') THEN 10 ELSE 0 END) +
        (CASE WHEN loan_amount / annual_income > 0.5 THEN 10 ELSE 0 END) +
        (CASE WHEN grade IN ('E', 'F', 'G') THEN 15 ELSE 0 END) +
        (CASE WHEN purpose IN ('credit_card', 'debt_consolidation') THEN 5 ELSE 0 END)
        AS risk_score
    FROM loans
    WHERE fico_range_low IS NOT NULL 
        AND annual_income IS NOT NULL 
        AND dti_ratio IS NOT NULL
        AND loan_status IS NOT NULL
)
SELECT 
    CONCAT('Profile ', ROW_NUMBER() OVER (ORDER BY risk_score DESC)) as profile_rank,
    fico_range_low,
    employment_length,
    ROUND(dti_ratio, 2) as dti_ratio,
    purpose,
    grade,
    ROUND(loan_amount, 2) as loan_amount,
    ROUND(annual_income, 2) as annual_income,
    risk_score,
    loan_status
FROM risk_profiles
ORDER BY risk_score DESC
LIMIT 5;

-- ==============================================
-- 2. TIME-BASED DEFAULT TREND ANALYSIS
-- ==============================================

-- Default trends by year
SELECT 
    YEAR(issue_date) as loan_year,
    COUNT(*) as total_loans,
    SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) as defaulted_loans,
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as default_rate,
    ROUND(SUM(loan_amount) / 1000000, 2) as total_loan_amount_millions,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount,
    ROUND(AVG(fico_range_low), 0) as avg_fico_score
FROM loans
WHERE issue_date IS NOT NULL 
    AND loan_status IS NOT NULL
    AND YEAR(issue_date) >= 2007
GROUP BY YEAR(issue_date)
ORDER BY loan_year;

-- Default trends by quarter (using window functions)
SELECT 
    YEAR(issue_date) as loan_year,
    QUARTER(issue_date) as loan_quarter,
    COUNT(*) as total_loans,
    SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) as defaulted_loans,
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as default_rate,
    -- Calculate quarter-over-quarter change
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) - 
    LAG(ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2)) 
    OVER (ORDER BY YEAR(issue_date), QUARTER(issue_date)) as qoq_change,
    -- Calculate year-over-year change
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) - 
    LAG(ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2), 4) 
    OVER (ORDER BY YEAR(issue_date), QUARTER(issue_date)) as yoy_change
FROM loans
WHERE issue_date IS NOT NULL 
    AND loan_status IS NOT NULL
    AND YEAR(issue_date) >= 2010
GROUP BY YEAR(issue_date), QUARTER(issue_date)
ORDER BY loan_year, loan_quarter;

-- ==============================================
-- 3. DEFAULT RATES BY LOAN PURPOSE COMPARISON
-- ==============================================

-- Comprehensive loan purpose analysis with subqueries
WITH purpose_stats AS (
    SELECT 
        purpose,
        COUNT(*) as total_loans,
        SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) as defaulted_loans,
        ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as default_rate,
        ROUND(AVG(loan_amount), 2) as avg_loan_amount,
        ROUND(AVG(annual_income), 2) as avg_annual_income,
        ROUND(AVG(fico_range_low), 0) as avg_fico_score,
        ROUND(AVG(dti_ratio), 2) as avg_dti_ratio
    FROM loans
    WHERE purpose IS NOT NULL 
        AND loan_status IS NOT NULL
        AND purpose != 'other'
    GROUP BY purpose
),
purpose_rankings AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (ORDER BY default_rate DESC) as risk_rank,
        ROW_NUMBER() OVER (ORDER BY total_loans DESC) as volume_rank
    FROM purpose_stats
)
SELECT 
    purpose,
    total_loans,
    defaulted_loans,
    default_rate,
    risk_rank,
    volume_rank,
    avg_loan_amount,
    avg_annual_income,
    avg_fico_score,
    avg_dti_ratio,
    -- Risk assessment
    CASE 
        WHEN default_rate > 20 THEN 'Very High Risk'
        WHEN default_rate BETWEEN 15 AND 20 THEN 'High Risk'
        WHEN default_rate BETWEEN 10 AND 15 THEN 'Medium Risk'
        WHEN default_rate BETWEEN 5 AND 10 THEN 'Low Risk'
        ELSE 'Very Low Risk'
    END as risk_category
FROM purpose_rankings
ORDER BY default_rate DESC;

-- ==============================================
-- 4. APPLICANT RISK RANKING SYSTEM
-- ==============================================

-- Comprehensive risk ranking using multiple factors
WITH risk_calculations AS (
    SELECT 
        loan_id,
        loan_amount,
        annual_income,
        fico_range_low,
        employment_length,
        dti_ratio,
        revol_util,
        delinq_2yrs,
        purpose,
        grade,
        loan_status,
        -- Credit score risk (0-40 points)
        CASE 
            WHEN fico_range_low >= 800 THEN 0
            WHEN fico_range_low >= 740 THEN 5
            WHEN fico_range_low >= 670 THEN 15
            WHEN fico_range_low >= 580 THEN 25
            ELSE 40
        END as credit_risk,
        -- Income stability risk (0-20 points)
        CASE 
            WHEN employment_length = '10+ years' THEN 0
            WHEN employment_length IN ('8 years', '9 years') THEN 2
            WHEN employment_length IN ('5 years', '6 years', '7 years') THEN 5
            WHEN employment_length IN ('3 years', '4 years') THEN 10
            WHEN employment_length IN ('1 year', '2 years') THEN 15
            WHEN employment_length = '< 1 year' THEN 20
            ELSE 15
        END as employment_risk,
        -- Debt burden risk (0-25 points)
        CASE 
            WHEN dti_ratio < 10 THEN 0
            WHEN dti_ratio < 20 THEN 5
            WHEN dti_ratio < 30 THEN 10
            WHEN dti_ratio < 40 THEN 20
            ELSE 25
        END as dti_risk,
        -- Loan amount risk (0-15 points)
        CASE 
            WHEN loan_amount / annual_income < 0.2 THEN 0
            WHEN loan_amount / annual_income < 0.4 THEN 5
            WHEN loan_amount / annual_income < 0.6 THEN 10
            ELSE 15
        END as amount_risk
    FROM loans
    WHERE fico_range_low IS NOT NULL 
        AND annual_income IS NOT NULL 
        AND dti_ratio IS NOT NULL
        AND loan_status IS NOT NULL
),
final_risk_scores AS (
    SELECT 
        *,
        credit_risk + employment_risk + dti_risk + amount_risk as total_risk_score,
        -- Calculate risk percentile
        PERCENT_RANK() OVER (ORDER BY credit_risk + employment_risk + dti_risk + amount_risk) as risk_percentile
    FROM risk_calculations
)
SELECT 
    loan_id,
    ROUND(loan_amount, 2) as loan_amount,
    ROUND(annual_income, 2) as annual_income,
    fico_range_low,
    employment_length,
    ROUND(dti_ratio, 2) as dti_ratio,
    purpose,
    grade,
    credit_risk,
    employment_risk,
    dti_risk,
    amount_risk,
    total_risk_score,
    ROUND(risk_percentile * 100, 2) as risk_percentile,
    -- Risk category
    CASE 
        WHEN total_risk_score <= 20 THEN 'Low Risk'
        WHEN total_risk_score <= 40 THEN 'Medium Risk'
        WHEN total_risk_score <= 60 THEN 'High Risk'
        ELSE 'Very High Risk'
    END as risk_category,
    loan_status,
    -- Actual vs predicted
    CASE 
        WHEN loan_status = 'Default' AND total_risk_score > 50 THEN 'Correctly Predicted High Risk'
        WHEN loan_status = 'Good' AND total_risk_score <= 30 THEN 'Correctly Predicted Low Risk'
        WHEN loan_status = 'Default' AND total_risk_score <= 30 THEN 'False Negative (Missed Risk)'
        WHEN loan_status = 'Good' AND total_risk_score > 50 THEN 'False Positive (Overestimated Risk)'
        ELSE 'Borderline'
    END as prediction_accuracy
FROM final_risk_scores
ORDER BY total_risk_score DESC, risk_percentile DESC
LIMIT 20;

-- ==============================================
-- 5. ADVANCED CORRELATION ANALYSIS
-- ==============================================

-- Correlation between multiple risk factors
WITH correlation_data AS (
    SELECT 
        fico_range_low,
        dti_ratio,
        revol_util,
        delinq_2yrs,
        CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END as default_flag,
        loan_amount,
        annual_income,
        CASE 
            WHEN employment_length = '10+ years' THEN 10
            WHEN employment_length = '9 years' THEN 9
            WHEN employment_length = '8 years' THEN 8
            WHEN employment_length = '7 years' THEN 7
            WHEN employment_length = '6 years' THEN 6
            WHEN employment_length = '5 years' THEN 5
            WHEN employment_length = '4 years' THEN 4
            WHEN employment_length = '3 years' THEN 3
            WHEN employment_length = '2 years' THEN 2
            WHEN employment_length = '1 year' THEN 1
            WHEN employment_length = '< 1 year' THEN 0
            ELSE 5
        END as employment_years
    FROM loans
    WHERE fico_range_low IS NOT NULL 
        AND dti_ratio IS NOT NULL 
        AND revol_util IS NOT NULL
        AND annual_income IS NOT NULL
        AND loan_status IS NOT NULL
)
SELECT 
    'Risk Factor Correlations' as analysis_type,
    ROUND(AVG(fico_range_low), 0) as avg_fico,
    ROUND(AVG(dti_ratio), 2) as avg_dti,
    ROUND(AVG(revol_util), 2) as avg_revol_util,
    ROUND(AVG(employment_years), 1) as avg_employment_years,
    ROUND(AVG(default_flag) * 100, 2) as default_rate,
    -- Calculate correlation coefficients (simplified)
    ROUND(
        (COUNT(*) * SUM(fico_range_low * default_flag) - SUM(fico_range_low) * SUM(default_flag)) /
        SQRT((COUNT(*) * SUM(fico_range_low * fico_range_low) - SUM(fico_range_low) * SUM(fico_range_low)) *
             (COUNT(*) * SUM(default_flag * default_flag) - SUM(default_flag) * SUM(default_flag))), 4
    ) as fico_default_correlation,
    ROUND(
        (COUNT(*) * SUM(dti_ratio * default_flag) - SUM(dti_ratio) * SUM(default_flag)) /
        SQRT((COUNT(*) * SUM(dti_ratio * dti_ratio) - SUM(dti_ratio) * SUM(dti_ratio)) *
             (COUNT(*) * SUM(default_flag * default_flag) - SUM(default_flag) * SUM(default_flag))), 4
    ) as dti_default_correlation
FROM correlation_data;

-- ==============================================
-- 6. PORTFOLIO OPTIMIZATION INSIGHTS
-- ==============================================

-- Identify optimal loan criteria for different risk tolerances
WITH risk_segments AS (
    SELECT 
        CASE 
            WHEN fico_range_low >= 750 AND dti_ratio <= 20 AND employment_length IN ('5 years', '6 years', '7 years', '8 years', '9 years', '10+ years') 
                THEN 'Premium Segment'
            WHEN fico_range_low >= 700 AND dti_ratio <= 30 AND employment_length IN ('3 years', '4 years', '5 years', '6 years', '7 years', '8 years', '9 years', '10+ years') 
                THEN 'Prime Segment'
            WHEN fico_range_low >= 650 AND dti_ratio <= 40 
                THEN 'Near Prime Segment'
            WHEN fico_range_low >= 600 AND dti_ratio <= 50 
                THEN 'Subprime Segment'
            ELSE 'High Risk Segment'
        END as risk_segment,
        COUNT(*) as loan_count,
        SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) as defaulted_loans,
        ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as default_rate,
        ROUND(AVG(loan_amount), 2) as avg_loan_amount,
        ROUND(SUM(loan_amount) / 1000000, 2) as total_loan_amount_millions,
        ROUND(AVG(interest_rate), 2) as avg_interest_rate
    FROM loans
    WHERE fico_range_low IS NOT NULL 
        AND dti_ratio IS NOT NULL 
        AND loan_status IS NOT NULL
        AND interest_rate IS NOT NULL
    GROUP BY 
        CASE 
            WHEN fico_range_low >= 750 AND dti_ratio <= 20 AND employment_length IN ('5 years', '6 years', '7 years', '8 years', '9 years', '10+ years') 
                THEN 'Premium Segment'
            WHEN fico_range_low >= 700 AND dti_ratio <= 30 AND employment_length IN ('3 years', '4 years', '5 years', '6 years', '7 years', '8 years', '9 years', '10+ years') 
                THEN 'Prime Segment'
            WHEN fico_range_low >= 650 AND dti_ratio <= 40 
                THEN 'Near Prime Segment'
            WHEN fico_range_low >= 600 AND dti_ratio <= 50 
                THEN 'Subprime Segment'
            ELSE 'High Risk Segment'
        END
)
SELECT 
    risk_segment,
    loan_count,
    defaulted_loans,
    default_rate,
    avg_loan_amount,
    total_loan_amount_millions,
    avg_interest_rate,
    -- Calculate risk-adjusted return
    ROUND(avg_interest_rate - (default_rate * 0.5), 2) as risk_adjusted_return,
    -- Portfolio recommendation
    CASE 
        WHEN default_rate < 5 AND avg_interest_rate > 8 THEN 'Increase Allocation'
        WHEN default_rate BETWEEN 5 AND 10 AND avg_interest_rate > 12 THEN 'Maintain Allocation'
        WHEN default_rate > 15 THEN 'Reduce Allocation'
        ELSE 'Monitor Closely'
    END as portfolio_recommendation
FROM risk_segments
ORDER BY 
    CASE risk_segment
        WHEN 'Premium Segment' THEN 1
        WHEN 'Prime Segment' THEN 2
        WHEN 'Near Prime Segment' THEN 3
        WHEN 'Subprime Segment' THEN 4
        ELSE 5
    END;
