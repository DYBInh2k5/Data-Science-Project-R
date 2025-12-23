# Phân tích nâng cao: Correlation, Forecasting, Statistical Tests

source("scripts/setup.R")

# Đọc dữ liệu
if (!file.exists("data/sales_data.csv")) {
  source("scripts/data_generator.R")
}

sales_data <- read_csv("data/sales_data.csv", show_col_types = FALSE)

cat("🔬 Bắt đầu phân tích nâng cao...\n")

# 1. Phân tích tương quan
cat("\n📊 Phân tích ma trận tương quan...\n")
correlation_data <- sales_data %>%
  select(quantity, unit_price, total_sales, customer_age) %>%
  cor()

png("plots/correlation_matrix.png", width = 800, height = 600)
corrplot(correlation_data, 
         method = "color", 
         type = "upper",
         addCoef.col = "black",
         title = "Ma trận Tương quan các Biến số",
         mar = c(0,0,1,0))
dev.off()

# 2. Dự báo doanh thu (Time Series Forecasting)
cat("🔮 Thực hiện dự báo doanh thu...\n")

# Chuẩn bị dữ liệu time series
ts_data <- sales_data %>%
  group_by(date) %>%
  summarise(daily_revenue = sum(total_sales), .groups = "drop") %>%
  arrange(date)

# Tạo time series object
ts_revenue <- ts(ts_data$daily_revenue, frequency = 7) # Weekly seasonality

# Fit ARIMA model
arima_model <- auto.arima(ts_revenue)
forecast_result <- forecast(arima_model, h = 30) # Dự báo 30 ngày

# Plot forecast
png("plots/revenue_forecast.png", width = 1200, height = 600)
plot(forecast_result, 
     main = "Dự báo Doanh thu 30 ngày tới",
     xlab = "Thời gian", 
     ylab = "Doanh thu (VND)")
dev.off()

# 3. Phân tích thống kê theo nhóm
cat("📈 Phân tích thống kê theo khu vực...\n")

# ANOVA test - So sánh doanh thu giữa các khu vực
region_anova <- aov(total_sales ~ region, data = sales_data)
anova_summary <- summary(region_anova)

# Tukey HSD test cho multiple comparisons
tukey_result <- TukeyHSD(region_anova)

# Box plot theo khu vực
p3 <- ggplot(sales_data, aes(x = region, y = total_sales)) +
  geom_boxplot(aes(fill = region), alpha = 0.7) +
  scale_y_continuous(labels = scales::comma_format()) +
  labs(
    title = "Phân bố Doanh thu theo Khu vực",
    x = "Khu vực",
    y = "Doanh thu (VND)"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

ggsave("plots/revenue_by_region_boxplot.png", p3, width = 10, height = 6, dpi = 300)

# 4. Phân tích khách hàng theo độ tuổi và giới tính
cat("👥 Phân tích nhân khẩu học khách hàng...\n")

customer_analysis <- sales_data %>%
  group_by(customer_gender, age_group = cut(customer_age, breaks = c(0, 25, 35, 45, 55, 100), 
                                           labels = c("18-25", "26-35", "36-45", "46-55", "55+"))) %>%
  summarise(
    avg_spending = mean(total_sales),
    total_customers = n(),
    .groups = "drop"
  )

p4 <- ggplot(customer_analysis, aes(x = age_group, y = avg_spending, fill = customer_gender)) +
  geom_col(position = "dodge", alpha = 0.8) +
  scale_y_continuous(labels = scales::comma_format()) +
  labs(
    title = "Chi tiêu Trung bình theo Độ tuổi và Giới tính",
    x = "Nhóm tuổi",
    y = "Chi tiêu trung bình (VND)",
    fill = "Giới tính"
  ) +
  theme_minimal()

ggsave("plots/spending_by_demographics.png", p4, width = 10, height = 6, dpi = 300)

# Lưu kết quả thống kê
cat("\n💾 Lưu kết quả phân tích...\n")
if (!dir.exists("reports")) {
  dir.create("reports")
}

# Tạo báo cáo tóm tắt
sink("reports/statistical_summary.txt")
cat("=== BÁO CÁO PHÂN TÍCH THỐNG KÊ ===\n\n")
cat("1. ANOVA TEST - So sánh doanh thu giữa các khu vực:\n")
print(anova_summary)
cat("\n2. TUKEY HSD TEST - Multiple Comparisons:\n")
print(tukey_result)
cat("\n3. MÔ HÌNH ARIMA cho Dự báo:\n")
print(arima_model)
cat("\n4. THỐNG KÊ MÔ TẢ:\n")
print(summary(sales_data))
sink()

cat("✅ Phân tích nâng cao hoàn thành!\n")
cat("📁 Kiểm tra thư mục 'plots/' và 'reports/' để xem kết quả chi tiết.\n")