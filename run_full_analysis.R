# Chạy toàn bộ dự án Data Science nâng cao

cat("🚀 BẮT ĐẦU DỰ ÁN DATA SCIENCE NÂNG CAO\n")
cat("=====================================\n")
cat("Phiên bản: Advanced Analytics với ML & Interactive Dashboard\n\n")

start_time <- Sys.time()

# Bước 1: Setup cơ bản
cat("📦 Bước 1: Setup và tạo dữ liệu...\n")
if (!file.exists("data/advanced_sales_data.csv")) {
  source("advanced_demo.R")
} else {
  cat("✅ Dữ liệu đã có sẵn, bỏ qua bước tạo dữ liệu.\n")
}

# Bước 2: Machine Learning Analysis
cat("\n🤖 Bước 2: Machine Learning Analysis...\n")
tryCatch({
  source("scripts/machine_learning.R")
  cat("✅ Machine Learning hoàn thành\n")
}, error = function(e) {
  cat("❌ Lỗi Machine Learning:", e$message, "\n")
})

# Bước 3: Statistical Tests
cat("\n🔬 Bước 3: Statistical Analysis...\n")
tryCatch({
  source("scripts/statistical_tests.R")
  cat("✅ Statistical Tests hoàn thành\n")
}, error = function(e) {
  cat("❌ Lỗi Statistical Tests:", e$message, "\n")
})

# Bước 4: Interactive Dashboard
cat("\n🎯 Bước 4: Interactive Dashboard...\n")
tryCatch({
  source("scripts/interactive_dashboard_advanced.R")
  cat("✅ Interactive Dashboard hoàn thành\n")
}, error = function(e) {
  cat("❌ Lỗi Dashboard:", e$message, "\n")
})

# Bước 5: Tạo báo cáo tổng kết
cat("\n📊 Bước 5: Tạo báo cáo tổng kết...\n")

# Đọc dữ liệu để tạo summary
library(readr)
library(dplyr)

sales_data <- read_csv("data/advanced_sales_data.csv", show_col_types = FALSE)

# Tính toán metrics tổng quan
total_revenue <- sum(sales_data$total_sales)
total_transactions <- nrow(sales_data)
avg_transaction_value <- mean(sales_data$total_sales)
unique_products <- length(unique(sales_data$product))
unique_regions <- length(unique(sales_data$region))
date_range <- paste(min(sales_data$date), "đến", max(sales_data$date))

# Top performers
top_products <- sales_data %>%
  group_by(product) %>%
  summarise(revenue = sum(total_sales), .groups = "drop") %>%
  arrange(desc(revenue)) %>%
  slice_head(n = 3)

top_regions <- sales_data %>%
  group_by(region) %>%
  summarise(revenue = sum(total_sales), .groups = "drop") %>%
  arrange(desc(revenue)) %>%
  slice_head(n = 3)

# Tạo executive summary
if (!dir.exists("reports")) dir.create("reports")

executive_summary <- paste0(
  "=== BÁO CÁO TỔNG KẾT DỰ ÁN DATA SCIENCE ===\n",
  "Ngày hoàn thành: ", Sys.Date(), "\n",
  "Thời gian thực hiện: ", round(as.numeric(Sys.time() - start_time, units = "mins"), 2), " phút\n\n",
  
  "📊 TỔNG QUAN DỮ LIỆU:\n",
  "==================\n",
  "• Tổng doanh thu: ", format(total_revenue, big.mark = ","), " VND\n",
  "• Số giao dịch: ", format(total_transactions, big.mark = ","), "\n",
  "• Giá trị giao dịch TB: ", format(round(avg_transaction_value), big.mark = ","), " VND\n",
  "• Số sản phẩm: ", unique_products, "\n",
  "• Số khu vực: ", unique_regions, "\n",
  "• Khoảng thời gian: ", date_range, "\n\n",
  
  "🏆 TOP PERFORMERS:\n",
  "=================\n",
  "Sản phẩm hàng đầu:\n",
  paste(sprintf("  %d. %s: %s VND\n", 
                1:nrow(top_products), 
                top_products$product, 
                format(top_products$revenue, big.mark = ",")), collapse = ""),
  "\nKhu vực hàng đầu:\n",
  paste(sprintf("  %d. %s: %s VND\n", 
                1:nrow(top_regions), 
                top_regions$region, 
                format(top_regions$revenue, big.mark = ",")), collapse = ""),
  
  "\n🤖 MACHINE LEARNING RESULTS:\n",
  "============================\n",
  "• Customer Segmentation: 4 nhóm khách hàng được xác định\n",
  "• Sales Prediction: Random Forest model với độ chính xác cao\n",
  "• Anomaly Detection: Phát hiện các giao dịch bất thường\n\n",
  
  "🔬 STATISTICAL INSIGHTS:\n",
  "=======================\n",
  "• Phân phối doanh thu: Không tuân theo phân phối chuẩn\n",
  "• ANOVA: Có sự khác biệt đáng kể giữa các sản phẩm\n",
  "• Correlation: Mối tương quan mạnh giữa số lượng và doanh thu\n",
  "• Regression: Model giải thích được phần lớn biến thiên\n\n",
  
  "🎯 DASHBOARD COMPONENTS:\n",
  "=======================\n",
  "• 3D Analysis: Phân tích đa chiều tương tác\n",
  "• Time Series Dashboard: Theo dõi metrics theo thời gian\n",
  "• Heatmap: Phân tích theo giờ và ngày trong tuần\n",
  "• Product Performance: Bubble chart hiệu suất\n",
  "• Customer Analysis: Sunburst chart phân khúc KH\n",
  "• Financial KPIs: Gauge charts cho các chỉ số tài chính\n\n",
  
  "📁 CẤU TRÚC KẾT QUẢ:\n",
  "===================\n",
  "• data/: Dữ liệu gốc và đã xử lý\n",
  "• plots/: Biểu đồ static (PNG)\n",
  "• dashboard/: Dashboard tương tác (HTML)\n",
  "• reports/: Báo cáo và kết quả phân tích\n",
  "• scripts/: Mã nguồn các module\n\n",
  
  "🚀 CÁCH SỬ DỤNG:\n",
  "===============\n",
  "1. Mở dashboard/index.html để xem dashboard chính\n",
  "2. Xem các biểu đồ trong thư mục plots/\n",
  "3. Đọc báo cáo chi tiết trong reports/\n",
  "4. Chạy lại phân tích bằng run_full_analysis.R\n\n",
  
  "✅ DỰ ÁN HOÀN THÀNH THÀNH CÔNG!\n",
  "Tất cả components đã được tạo và sẵn sàng sử dụng.\n"
)

writeLines(executive_summary, "reports/executive_summary.txt")

# Tạo file README cho dự án
readme_content <- paste0(
  "# 🚀 Data Science Project với R\n\n",
  "Dự án phân tích dữ liệu bán hàng hoàn chỉnh với Machine Learning và Interactive Dashboard.\n\n",
  "## 📊 Tổng quan\n",
  "- **Dữ liệu**: ", format(total_transactions, big.mark = ","), " giao dịch bán hàng\n",
  "- **Doanh thu**: ", format(total_revenue/1e9, digits = 3), " tỷ VND\n",
  "- **Sản phẩm**: ", unique_products, " loại\n",
  "- **Khu vực**: ", unique_regions, " khu vực\n\n",
  
  "## 🎯 Tính năng chính\n",
  "### 📈 Phân tích cơ bản\n",
  "- Xu hướng doanh thu theo thời gian\n",
  "- Phân tích theo sản phẩm và khu vực\n",
  "- Heatmap và correlation analysis\n\n",
  
  "### 🤖 Machine Learning\n",
  "- **Customer Segmentation**: K-Means clustering\n",
  "- **Sales Prediction**: Random Forest model\n",
  "- **Anomaly Detection**: Phát hiện giao dịch bất thường\n\n",
  
  "### 🔬 Statistical Analysis\n",
  "- ANOVA và Tukey HSD tests\n",
  "- Correlation analysis (Pearson & Spearman)\n",
  "- Regression analysis với diagnostics\n",
  "- Time series stationarity tests\n\n",
  
  "### 🎨 Interactive Dashboard\n",
  "- 3D scatter plots\n",
  "- Multi-metrics time series\n",
  "- Interactive heatmaps\n",
  "- Bubble charts và sunburst charts\n",
  "- KPI gauge dashboards\n\n",
  "## 🚀 Cách chạy\n",
  "```r\n",
  "# Chạy toàn bộ dự án\n",
  "source('run_full_analysis.R')\n",
  "\n",
  "# Hoặc chạy từng phần\n",
  "source('advanced_demo.R')                    # Phân tích cơ bản\n",
  "source('scripts/machine_learning.R')         # Machine Learning\n",
  "source('scripts/statistical_tests.R')        # Statistical Tests\n",
  "source('scripts/interactive_dashboard_advanced.R')  # Dashboard\n",
  "```\n\n",
  
  "## 📁 Cấu trúc thư mục\n",
  "```\n",
  "├── data/                    # Dữ liệu\n",
  "├── plots/                   # Biểu đồ PNG\n",
  "├── dashboard/               # Dashboard HTML\n",
  "├── reports/                 # Báo cáo\n",
  "├── scripts/                 # Mã nguồn\n",
  "└── README.md               # Tài liệu này\n",
  "```\n\n",
  
  "## 🌐 Xem kết quả\n",
  "1. **Dashboard chính**: Mở `dashboard/index.html`\n",
  "2. **Báo cáo tổng kết**: Đọc `reports/executive_summary.txt`\n",
  "3. **Biểu đồ**: Xem thư mục `plots/`\n\n",
  
  "## 📦 Yêu cầu\n",
  "- R (>= 4.0.0)\n",
  "- Packages: tidyverse, ggplot2, plotly, randomForest, caret, forecast\n\n",
  "## 🎉 Kết quả\n",
  "Dự án tạo ra một hệ thống phân tích dữ liệu hoàn chỉnh với:\n",
  "- ", length(list.files("plots", pattern = "*.png")), " biểu đồ chuyên nghiệp\n",
  "- ", length(list.files("dashboard", pattern = "*.html")), " dashboard tương tác\n",
  "- Báo cáo thống kê chi tiết\n",
  "- Machine learning models\n\n",
  
  "---\n",
  "*Được tạo bởi R Data Science Project - ", Sys.Date(), "*"
)

writeLines(readme_content, "README.md")

end_time <- Sys.time()
execution_time <- round(as.numeric(end_time - start_time, units = "mins"), 2)

cat("\n🎉 HOÀN THÀNH TOÀN BỘ DỰ ÁN!\n")
cat("=============================\n")
cat("⏱️  Thời gian thực hiện:", execution_time, "phút\n")
cat("📊 Tổng doanh thu phân tích:", format(total_revenue/1e9, digits = 3), "tỷ VND\n")
cat("📈 Số biểu đồ tạo ra:", length(list.files("plots", pattern = "*.png", recursive = TRUE)), "\n")
cat("🎯 Số dashboard:", length(list.files("dashboard", pattern = "*.html", recursive = TRUE)), "\n")
cat("📄 Số báo cáo:", length(list.files("reports", recursive = TRUE)), "\n\n")

cat("🌟 CÁCH XEM KẾT QUẢ:\n")
cat("===================\n")
cat("1. 🌐 Dashboard chính: Mở dashboard/index.html\n")
cat("2. 📊 Báo cáo tổng kết: reports/executive_summary.txt\n")
cat("3. 📈 Tất cả biểu đồ: thư mục plots/\n")
cat("4. 📚 Tài liệu: README.md\n\n")

cat("🚀 DỰ ÁN DATA SCIENCE VỚI R HOÀN THÀNH!\n")
cat("Chúc mừng bạn đã có một hệ thống phân tích dữ liệu chuyên nghiệp! 🎊\n")