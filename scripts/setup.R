# Setup và cài đặt các package cần thiết
# Chạy file này trước khi bắt đầu phân tích

# Danh sách các package cần thiết
required_packages <- c(
  "tidyverse",    # Bộ công cụ data manipulation
  "ggplot2",      # Visualization
  "dplyr",        # Data manipulation
  "readr",        # Đọc dữ liệu
  "lubridate",    # Xử lý ngày tháng
  "forecast",     # Time series forecasting
  "corrplot",     # Correlation plots
  "plotly",       # Interactive plots
  "knitr",        # Report generation
  "rmarkdown"     # Markdown reports
)

# Hàm kiểm tra và cài đặt package
install_if_missing <- function(package) {
  if (!require(package, character.only = TRUE)) {
    install.packages(package, dependencies = TRUE)
    library(package, character.only = TRUE)
  }
}

# Cài đặt và load tất cả packages
cat("Đang cài đặt và load các package...\n")
sapply(required_packages, install_if_missing)

cat("✅ Hoàn thành setup! Tất cả packages đã sẵn sàng.\n")