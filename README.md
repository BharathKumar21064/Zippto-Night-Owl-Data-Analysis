#  Zippto Night Owl – Data Analytics Project

## Project Overview

Zippto Night Owl is an end-to-end data analytics project focused on understanding customer ordering patterns, business performance, delivery operations, and the impact of free-delivery experiments.

The project analyzes order data to identify actionable business insights and opportunities to improve operational efficiency and customer engagement.

##  Project Objectives

- Analyze day vs night ordering behaviour.
- Identify city-wise revenue and contribution.
- Evaluate Average Order Value (AOV).
- Analyze delivery performance.
- Understand customer repeat-order behaviour.
- Evaluate the impact of free delivery on night orders.
- Generate actionable business recommendations.

## 🛠️ Tools & Technologies

- Python
- Pandas
- NumPy
- Matplotlib
- Jupyter Notebook
- Git & GitHub

## 📂 Project Structure

```text
Zippto-Night-Owl/
│
├── data/
│   ├── orders.csv
│   ├── customers.csv
│   ├── stores.csv
│   ├── riders.csv
│   └── experiment_assignment.csv
│
├── notebooks/
│   └── Zippto_Night_Owl_Analysis.ipynb
│
├── charts/
│
├── business_insights.txt
├── delivery_performance_summary.csv
│
└── README.md
```

## 📊 Key Analysis & Findings

### 1. City-wise Net GMV
- Bengaluru generated the highest Net GMV.
- Mumbai ranked second among the analyzed cities.

### 2. City-wise Contribution
- Bengaluru and Mumbai recorded positive total contributions.
- Hyderabad and Gurugram recorded negative total contributions.

### 3. Day vs Night Order Distribution
- Day orders accounted for 79.69% of orders.
- Night orders accounted for 20.31%.

### 4. Average Order Value (AOV)

| Category | AOV |
|---|---:|
| Day | ₹568.68 |
| Night | ₹518.01 |

Day orders recorded a higher average order value than night orders.

### 5. Delivery Performance
Delivery performance was analyzed by comparing on-time delivery percentages between day and night orders.

### 6. Free-Delivery Experiment

| Metric | Result |
|---|---:|
| Free-delivery group | 0.8812 |
| Control group | 0.8017 |
| Relative lift | +9.91% |

The free-delivery group recorded approximately 9.91% higher average night-order frequency per assigned user.

## 💡 Business Recommendations

1. Strengthen operations in high-performing cities.
2. Investigate negative city-level contributions to improve profitability.
3. Explore strategies to increase night-time order frequency.
4. Study factors contributing to higher daytime AOV.
5. Monitor delivery performance across different time periods.
6. Evaluate free-delivery campaigns before wider implementation.
7. Focus on customer retention and repeat-order behaviour.

## ⚙️ Project Workflow

1. Data loading and exploration.
2. Data cleaning and preprocessing.
3. Exploratory Data Analysis (EDA).
4. Business question analysis.
5. Data visualization.
6. Business insights and recommendations.
7. Documentation and GitHub publishing.

## 🚀 How to Run the Project

1. Clone or download this repository.
2. Install the required Python libraries.

```bash
pip install pandas numpy matplotlib jupyter
```

3. Open Jupyter Notebook.

```bash
jupyter notebook
```

4. Open the project notebook.
5. Ensure the dataset paths are configured correctly.
6. Run the notebook cells sequentially.

## 👨‍💻 Skills Demonstrated

- Data Cleaning
- Exploratory Data Analysis
- Data Manipulation using Pandas
- Data Visualization
- Business Analysis
- Experiment Analysis
- Insight Generation
- Python Programming


---

# SQL Analysis – Zippto Night Owl

## Project Overview
This folder contains SQL queries developed to analyze the Zippto Night Owl food delivery dataset. SQL was used to extract, aggregate, and analyze business data to identify meaningful operational insights.

## Objectives
- Analyze total orders and revenue.
- Identify top-performing cities.
- Evaluate customer ordering patterns.
- Analyze store performance.
- Examine rider performance.
- Understand delivery time and delays.
- Identify business trends and opportunities.

## SQL Concepts Used
- SELECT statements
- WHERE conditions
- GROUP BY and ORDER BY
- Aggregate functions (COUNT, SUM, AVG)
- DISTINCT
- JOINS
- Subqueries
- CASE statements
- Date and time functions

## Dataset Tables
- Orders
- Customers
- Stores
- Riders
- Experiment Assignment
- Cost Rider by Hour
- Cost Sheet

## Key Business Insights
SQL queries help identify:
- Revenue contribution across cities.
- Customer purchasing patterns.
- High-performing stores.
- Rider workload distribution.
- Delivery performance.
- Operational cost patterns.

## Tools Used
- SQL
- SQLite
- Jupyter Notebook

## Project Outcome
This SQL analysis demonstrates practical database querying skills and the ability to transform raw food-delivery data into useful business insights for decision-making.

**Project:** Zippto Night Owl – Food Delivery Business Analytics



## Power BI Dashboard

An interactive Power BI dashboard developed to analyze Zippto Night Owl's food delivery business.

### Dashboard Features
- Business Overview
- Customer & City Analysis
- Delivery Performance
- Hourly Order Distribution
- Delivery Delay Analysis

### Tools Used
- Microsoft Power BI
- DAX

[View Power BI Dashboard](Round_2_PowerBI/Zippto_Night_Owl.pbix)

## 🏁 Conclusion

This project demonstrates the use of Python-based data analytics to understand customer behaviour, evaluate business performance, and identify opportunities for operational improvement.

The analysis provides insights into city-wise performance, ordering patterns, delivery operations, and free-delivery experiment outcomes.

---

**Project:** Zippto Night Owl  
**Domain:** Data Analytics  
**Tools:** Python, Pandas, NumPy, Matplotlib, Jupyter Notebook
