# Script phân tích chính
# Chạy file này để thực hiện toàn bộ phân tích

# Load libraries
source("scripts/setup.R")

# Tạo dữ liệu nếu chưa có
if (!file.exists("data/sales_data.csv")) {
  cat("Không tìm thấy dữ liệu. Đang tạo dữ liệu mẫu...\n")
  source("scripts/data_generator.R")
}

# Đọc dữ liệu
cat("📖 Đang đọc dữ liệu...\n")
sales_data <- read_csv("data/sales_data.csv", show_col_types = FALSE)

# Tạo thư mục plots nếu chưa có
if (!dir.exists("plots")) {
  dir.create("plots")
}

cat("🔍 Bắt đầu phân tích dữ liệu...\n")

# 1. Tổng quan dữ liệu
cat("\n=== TỔNG QUAN DỮ LIỆU ===\n")
cat("Số bản ghi:", nrow(sales_data), "\n")
cat("Số cột:", ncol(sales_data), "\n")
cat("Khoảng thời gian:", min(sales_data$date), "đến", max(sales_data$date), "\n")
cat("Tổng doanh thu:", format(sum(sales_data$total_sales), big.mark = ","), "VND\n")

# 2. Phân tích theo thời gian
cat("\n📈 Tạo biểu đồ xu hướng doanh thu theo thời gian...\n")
monthly_sales <- sales_data %>%
  group_by(year_month = floor_date(date, "month")) %>%
  summarise(
    total_revenue = sum(total_sales),
    total_quantity = sum(quantity),
    avg_order_value = mean(total_sales),
    .groups = "drop"
  )

p1 <- ggplot(monthly_sales, aes(x = year_month, y = total_revenue)) +
  geom_line(color = "blue", size = 1) +
  geom_point(color = "red", size = 2) +
  scale_y_continuous(labels = scales::comma_format()) +
  labs(
    title = "Xu hướng Doanh thu theo Tháng",
    x = "Tháng",
    y = "Doanh thu (VND)",
    caption = "Dữ liệu: Sales Analysis Project"
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave("plots/monthly_revenue_trend.png", p1, width = 12, height = 6, dpi = 300)

# 3. Phân tích theo sản phẩm
cat("📊 Phân tích theo sản phẩm...\n")
product_analysis <- sales_data %>%
  group_by(product) %>%
  summarise(
    total_revenue = sum(total_sales),
    total_quantity = sum(quantity),
    avg_price = mean(unit_price),
    .groups = "drop"
  ) %>%
  arrange(desc(total_revenue))

p2 <- ggplot(product_analysis, aes(x = reorder(product, total_revenue), y = total_revenue)) +
  geom_col(fill = "steelblue", alpha = 0.8) +
  coord_flip() +
  scale_y_continuous(labels = scales::comma_format()) +
  labs(
    title = "Doanh thu theo Sản phẩm",
    x = "Sản phẩm",
    y = "Tổng doanh thu (VND)"
  ) +
  theme_minimal()

ggsave("plots/revenue_by_product.png", p2, width = 10, height = 6, dpi = 300)

cat("✅ Phân tích hoàn thành! Kiểm tra thư mục 'plots/' để xem kết quả.\n")