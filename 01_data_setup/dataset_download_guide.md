# Dataset Download Guide

## Kaggle Lending Club Loan Dataset

### Step 1: Access the Dataset
1. Go to [Kaggle Lending Club Dataset](https://www.kaggle.com/datasets/wordsforthewise/lending-club)
2. You'll need a Kaggle account (free registration available)
3. Click "Download" to get the dataset

### Step 2: Dataset Information
- **File Format**: CSV
- **Size**: ~1.5GB (compressed)
- **Records**: ~2.2 million loan records
- **Time Period**: 2007-2018
- **Key Features**: 
  - Loan amounts and terms
  - Borrower demographics
  - Credit scores and history
  - Employment information
  - Loan status and outcomes

### Step 3: Alternative Access (if Kaggle unavailable)
If you cannot access Kaggle, you can use a sample dataset with similar structure:

```sql
-- Sample data structure for testing
-- This will be provided in the schema creation script
```

### Step 4: Data Preparation
1. Extract the downloaded ZIP file
2. The main file is typically named `accepted_2007_to_2018Q4.csv`
3. For this tutorial, we'll focus on key columns relevant to risk analysis

### Important Notes
- The full dataset is large - consider using a subset for initial analysis
- Some columns may have missing values that need handling
- Date formats may need conversion for time-based analysis
