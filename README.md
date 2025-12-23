# 🚀 Data Science Project với R

Dự án phân tích dữ liệu bán hàng hoàn chỉnh với Machine Learning và Interactive Dashboard.

## 📊 Tổng quan
- **Dữ liệu**: 1,500 giao dịch bán hàng
- **Doanh thu**: 125 tỷ VND
- **Sản phẩm**: 5 loại
- **Khu vực**: 3 khu vực

## 🎯 Tính năng chính
### 📈 Phân tích cơ bản
- Xu hướng doanh thu theo thời gian
- Phân tích theo sản phẩm và khu vực
- Heatmap và correlation analysis

### 🤖 Machine Learning
- **Customer Segmentation**: K-Means clustering
- **Sales Prediction**: Random Forest model
- **Anomaly Detection**: Phát hiện giao dịch bất thường

### 🔬 Statistical Analysis
- ANOVA và Tukey HSD tests
- Correlation analysis (Pearson & Spearman)
- Regression analysis với diagnostics
- Time series stationarity tests

### 🎨 Interactive Dashboard
- 3D scatter plots
- Multi-metrics time series
- Interactive heatmaps
- Bubble charts và sunburst charts
- KPI gauge dashboards

## 🚀 Cách chạy
```r
# Chạy toàn bộ dự án
source('run_full_analysis.R')

# Hoặc chạy từng phần
source('advanced_demo.R')                    # Phân tích cơ bản
source('scripts/machine_learning.R')         # Machine Learning
source('scripts/statistical_tests.R')        # Statistical Tests
source('scripts/interactive_dashboard_advanced.R')  # Dashboard
```

## 📁 Cấu trúc thư mục
```
├── data/                    # Dữ liệu
├── plots/                   # Biểu đồ PNG
├── dashboard/               # Dashboard HTML
├── reports/                 # Báo cáo
├── scripts/                 # Mã nguồn
└── README.md               # Tài liệu này
```

## 🌐 Xem kết quả
1. **Dashboard chính**: Mở `dashboard/index.html`
2. **Báo cáo tổng kết**: Đọc `reports/executive_summary.txt`
3. **Biểu đồ**: Xem thư mục `plots/`

## 📦 Yêu cầu
- R (>= 4.0.0)
- Packages: tidyverse, ggplot2, plotly, randomForest, caret, forecast

## 🎉 Kết quả
Dự án tạo ra một hệ thống phân tích dữ liệu hoàn chỉnh với:
- 6 biểu đồ chuyên nghiệp
- 1 dashboard tương tác
- Báo cáo thống kê chi tiết
- Machine learning models

---
*Được tạo bởi R Data Science Project - 2025-12-23*
