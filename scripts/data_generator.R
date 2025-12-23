# Tạo dữ liệu mẫu cho dự án
# File này tạo ra dataset bán hàng giả lập để phân tích

library(tidyverse)
library(lubridate)

# Set seed để kết quả có thể reproduce
set.seed(123)

# Tạo dữ liệu bán hàng
generate_sales_data <- function(n_records = 1000) {
  
  # Tạo ngày từ 2022-01-01 đến 2024-12-31
  start_date <- as.Date("2022-01-01")
  end_date <- as.Date("2024-12-31")
  
  # Danh sách sản phẩm
  products <- c("Laptop", "Điện thoại", "Tablet", "Tai nghe", "Chuột", 
                "Bàn phím", "Màn hình", "Loa", "Webcam", "Ổ cứng")
  
  # Danh sách khu vực
  regions <- c("Hà Nội", "TP.HCM", "Đà Nẵng", "Cần Thơ", "Hải Phòng")
  
  # Tạo dataframe
  sales_data <- tibble(
    date = sample(seq(start_date, end_date, by = "day"), n_records, replace = TRUE),
    product = sample(products, n_records, replace = TRUE),
    region = sample(regions, n_records, replace = TRUE),
    quantity = sample(1:20, n_records, replace = TRUE),
    unit_price = round(runif(n_records, 100000, 5000000), -3), # Giá từ 100k-5M VND
    customer_age = sample(18:65, n_records, replace = TRUE),
    customer_gender = sample(c("Nam", "Nữ"), n_records, replace = TRUE, prob = c(0.6, 0.4))
  ) %>%
    mutate(
      total_sales = quantity * unit_price,
      month = month(date),
      year = year(date),
      quarter = quarter(date),
      weekday = wday(date, label = TRUE)
    ) %>%
    arrange(date)
  
  return(sales_data)
}

# Tạo dữ liệu
cat("Đang tạo dữ liệu bán hàng...\n")
sales_data <- generate_sales_data(1500)

# Tạo thư mục data nếu chưa có
if (!dir.exists("data")) {
  dir.create("data")
}

# Lưu dữ liệu
write_csv(sales_data, "data/sales_data.csv")
cat("✅ Đã tạo và lưu dữ liệu vào data/sales_data.csv\n")
cat(paste("📊 Tổng cộng:", nrow(sales_data), "bản ghi\n"))
cat(paste("📅 Từ ngày:", min(sales_data$date), "đến", max(sales_data$date), "\n"))