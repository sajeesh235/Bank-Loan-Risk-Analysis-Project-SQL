# Quick Start Guide - Bank Loan Risk Analysis

## 🚀 Getting Started in 5 Steps

### Step 1: Download the Dataset
1. Go to [Kaggle Lending Club Dataset](https://www.kaggle.com/datasets/wordsforthewise/lending-club)
2. Create a free Kaggle account if needed
3. Download the `accepted_2007_to_2018Q4.csv` file
4. Extract the ZIP file to your working directory

### Step 2: Set Up Your Database
```sql
-- Create database
CREATE DATABASE bank_loan_analysis;
USE bank_loan_analysis;

-- Run the schema creation script
SOURCE 01_data_setup/schema_creation.sql;
```

### Step 3: Load Your Data
```sql
-- Update the file path in the data loading script
-- Then run:
SOURCE 01_data_setup/data_loading_queries.sql;
```

### Step 4: Run Exploratory Analysis
```sql
-- Execute basic analysis queries
SOURCE 02_exploratory_analysis/exploratory_queries.sql;
```

### Step 5: Advanced Analysis
```sql
-- Run complex analytical queries
SOURCE 03_advanced_analysis/advanced_queries.sql;
```

## 📊 Key Queries to Start With

### 1. Overall Portfolio Health
```sql
SELECT 
    loan_status,
    COUNT(*) as loan_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as percentage
FROM loans
WHERE loan_status IS NOT NULL
GROUP BY loan_status
ORDER BY loan_count DESC;
```

### 2. Default Rate by Credit Score
```sql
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
    ROUND(SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as default_rate
FROM loans
WHERE fico_range_low IS NOT NULL AND loan_status IS NOT NULL
GROUP BY 
    CASE 
        WHEN fico_range_low < 580 THEN 'Poor Credit (<580)'
        WHEN fico_range_low BETWEEN 580 AND 669 THEN 'Fair Credit (580-669)'
        WHEN fico_range_low BETWEEN 670 AND 739 THEN 'Good Credit (670-739)'
        WHEN fico_range_low BETWEEN 740 AND 799 THEN 'Very Good Credit (740-799)'
        WHEN fico_range_low >= 800 THEN 'Excellent Credit (800+)'
        ELSE 'Unknown'
    END
ORDER BY fico_range_low;
```

### 3. Risk Scoring Example
```sql
WITH risk_scores AS (
    SELECT 
        loan_id,
        loan_amount,
        annual_income,
        fico_range_low,
        dti_ratio,
        (CASE WHEN fico_range_low < 600 THEN 40 ELSE 0 END) +
        (CASE WHEN dti_ratio > 35 THEN 25 ELSE 0 END) +
        (CASE WHEN employment_length IN ('< 1 year', '1 year') THEN 20 ELSE 0 END)
        AS risk_score
    FROM loans
    WHERE fico_range_low IS NOT NULL AND dti_ratio IS NOT NULL
)
SELECT 
    CASE 
        WHEN risk_score <= 20 THEN 'Low Risk'
        WHEN risk_score <= 40 THEN 'Medium Risk'
        WHEN risk_score <= 60 THEN 'High Risk'
        ELSE 'Very High Risk'
    END as risk_category,
    COUNT(*) as loan_count,
    ROUND(AVG(risk_score), 2) as avg_risk_score
FROM risk_scores
GROUP BY 
    CASE 
        WHEN risk_score <= 20 THEN 'Low Risk'
        WHEN risk_score <= 40 THEN 'Medium Risk'
        WHEN risk_score <= 60 THEN 'High Risk'
        ELSE 'Very High Risk'
    END
ORDER BY avg_risk_score;
```

## 🎯 Expected Results

### Default Rate Analysis
- **Excellent Credit (800+)**: ~3% default rate
- **Good Credit (670-739)**: ~8% default rate  
- **Fair Credit (580-669)**: ~15% default rate
- **Poor Credit (<580)**: ~25% default rate

### Risk Categories
- **Low Risk**: 0-20 points (recommended for approval)
- **Medium Risk**: 21-40 points (approve with higher rates)
- **High Risk**: 41-60 points (decline or very high rates)
- **Very High Risk**: 61+ points (decline)

## 🔧 Troubleshooting

### Common Issues
1. **File Path Error**: Update the CSV file path in the data loading script
2. **Memory Issues**: Use a subset of data for initial testing
3. **Date Format**: Ensure your database supports the date format used

### Sample Data for Testing
If you can't access the full dataset, use this sample data:
```sql
INSERT INTO loans (loan_id, loan_amount, annual_income, fico_range_low, employment_length, loan_status, purpose, grade, dti_ratio) VALUES
('LP001001', 5000.00, 45000.00, 720, '5 years', 'Good', 'debt_consolidation', 'B', 15.5),
('LP001002', 15000.00, 75000.00, 680, '3 years', 'Good', 'home_improvement', 'C', 22.1),
('LP001003', 8000.00, 35000.00, 650, '2 years', 'Default', 'credit_card', 'D', 28.5),
('LP001004', 25000.00, 95000.00, 750, '8 years', 'Good', 'house', 'A', 18.2),
('LP001005', 12000.00, 55000.00, 620, '1 year', 'Default', 'debt_consolidation', 'E', 35.2);
```

## 📈 Next Steps

1. **Customize Risk Weights**: Adjust the risk scoring algorithm based on your business needs
2. **Add More Data**: Incorporate additional data sources for enhanced analysis
3. **Build Dashboards**: Create visualizations using the query results
4. **Implement Automation**: Set up automated risk monitoring systems
5. **Expand Analysis**: Add more sophisticated machine learning models

## 📚 Learning Resources

- **SQL Basics**: [W3Schools SQL Tutorial](https://www.w3schools.com/sql/)
- **Window Functions**: [SQL Window Functions Guide](https://www.sqlservertutorial.net/sql-server-window-functions/)
- **Risk Management**: [Credit Risk Analysis Best Practices](https://www.investopedia.com/terms/c/creditrisk.asp)

## 🆘 Support

If you encounter issues:
1. Check the troubleshooting section above
2. Review the detailed documentation in each folder
3. Ensure your SQL database supports all the functions used
4. Start with the sample data to test your setup

Happy analyzing! 🎉
