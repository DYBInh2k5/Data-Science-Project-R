# Demo nâng cao với ggplot2, dplyr và forecast

library(ggplot2)
library(dplyr)
library(readr)
library(lubridate)
library(forecast)
library(corrplot)

cat("🚀 DEMO NÂNG CAO - PHÂN TÍCH DỮ LIỆU VỚI R\n")
cat("==========================================\n\n")

# Tạo dữ liệu phức tạp hơn
set.seed(123)
n <- 365  # 1 năm dữ liệu

# Tạo dataset với trend và seasonality
dates <- seq(as.Date("2024-01-01"), by = "day", length.out = n)
products <- c("Laptop", "Phone", "Tablet", "Headphone", "Mouse")
regions <- c("Hà Nội", "TP.HCM", "Đà Nẵng")

# Tạo dữ liệu với pattern thực tế
sales_data <- expand.grid(
  date = dates[1:100],  # 100 ngày đầu
  product = products,
  region = regions
) %>%
  mutate(
    # Thêm seasonality và trend
    day_of_year = yday(date),
    month = month(date),
    weekday = wday(date),
    
    # Base quantity với seasonality
    base_quantity = 5 + 3 * sin(2 * pi * day_of_year / 365) + 
                   2 * sin(2 * pi * day_of_year / 7),
    
    # Product multiplier
    product_mult = case_when(
      product == "Phone" ~ 1.5,
      product == "Laptop" ~ 1.2,
      product == "Tablet" ~ 1.0,
      product == "Headphone" ~ 0.8,
      product == "Mouse" ~ 0.6
    ),
    
    # Region multiplier
    region_mult = case_when(
      region == "TP.HCM" ~ 1.3,
      region == "Hà Nội" ~ 1.2,
      region == "Đà Nẵng" ~ 1.0
    ),
    
    # Final quantity với noise
    quantity = pmax(1, round(base_quantity * product_mult * region_mult + rnorm(n(), 0, 1))),
    
    # Price với variation
    unit_price = case_when(
      product == "Laptop" ~ sample(c(15000000, 20000000, 25000000), n(), replace = TRUE),
      product == "Phone" ~ sample(c(8000000, 12000000, 15000000), n(), replace = TRUE),
      product == "Tablet" ~ sample(c(5000000, 8000000, 10000000), n(), replace = TRUE),
      product == "Headphone" ~ sample(c(500000, 1000000, 1500000), n(), replace = TRUE),
      product == "Mouse" ~ sample(c(200000, 500000, 800000), n(), replace = TRUE)
    ),
    
    total_sales = quantity * unit_price,
    customer_age = sample(18:65, n(), replace = TRUE),
    customer_gender = sample(c("Nam", "Nữ"), n(), replace = TRUE, prob = c(0.6, 0.4))
  )

cat("📊 Dữ liệu nâng cao đã được tạo:\n")
cat("- Số bản ghi:", nrow(sales_data), "\n")
cat("- Số sản phẩm:", length(unique(sales_data$product)), "\n")
cat("- Số khu vực:", length(unique(sales_data$region)), "\n")
cat("- Tổng doanh thu:", format(sum(sales_data$total_sales), big.mark = ","), "VND\n\n")

# Tạo thư mục nếu chưa có
if (!dir.exists("plots")) dir.create("plots")
if (!dir.exists("data")) dir.create("data")

# 1. Biểu đồ xu hướng doanh thu theo thời gian
cat("📈 Tạo biểu đồ xu hướng doanh thu...\n")
daily_sales <- sales_data %>%
  group_by(date) %>%
  summarise(total_revenue = sum(total_sales), .groups = "drop")

p1 <- ggplot(daily_sales, aes(x = date, y = total_revenue)) +
  geom_line(color = "steelblue", size = 1) +
  geom_smooth(method = "loess", color = "red", se = FALSE) +
  scale_y_continuous(labels = scales::comma_format()) +
  labs(
    title = "Xu hướng Doanh thu Hàng ngày",
    subtitle = "Với đường trend (màu đỏ)",
    x = "Ngày",
    y = "Doanh thu (VND)",
    caption = "Nguồn: Dữ liệu bán hàng 2024"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(size = 16, face = "bold"),
    plot.subtitle = element_text(size = 12, color = "gray60")
  )

ggsave("plots/advanced_revenue_trend.png", p1, width = 12, height = 6, dpi = 300)

# 2. Heatmap doanh thu theo sản phẩm và khu vực
cat("🔥 Tạo heatmap doanh thu...\n")
heatmap_data <- sales_data %>%
  group_by(product, region) %>%
  summarise(avg_revenue = mean(total_sales), .groups = "drop")

p2 <- ggplot(heatmap_data, aes(x = region, y = product, fill = avg_revenue)) +
  geom_tile(color = "white", size = 0.5) +
  scale_fill_gradient2(
    low = "lightblue", 
    mid = "yellow", 
    high = "red",
    midpoint = median(heatmap_data$avg_revenue),
    labels = scales::comma_format()
  ) +
  geom_text(aes(label = scales::comma(round(avg_revenue/1000000, 1))), 
            color = "black", size = 3) +
  labs(
    title = "Heatmap: Doanh thu Trung bình theo Sản phẩm và Khu vực",
    subtitle = "Số liệu tính bằng triệu VND",
    x = "Khu vực",
    y = "Sản phẩm",
    fill = "Doanh thu TB\n(VND)"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(size = 14, face = "bold"),
    axis.text.x = element_text(angle = 45, hjust = 1)
  )

ggsave("plots/revenue_heatmap.png", p2, width = 10, height = 6, dpi = 300)

# 3. Box plot phân tích phân phối
cat("📦 Tạo box plot phân tích phân phối...\n")
p3 <- ggplot(sales_data, aes(x = product, y = total_sales, fill = product)) +
  geom_boxplot(alpha = 0.7, outlier.color = "red") +
  scale_y_continuous(labels = scales::comma_format()) +
  scale_fill_brewer(type = "qual", palette = "Set2") +
  labs(
    title = "Phân phối Doanh thu theo Sản phẩm",
    subtitle = "Box plot với outliers (màu đỏ)",
    x = "Sản phẩm",
    y = "Doanh thu (VND)"
  ) +
  theme_minimal() +
  theme(
    legend.position = "none",
    axis.text.x = element_text(angle = 45, hjust = 1),
    plot.title = element_text(size = 14, face = "bold")
  )

ggsave("plots/revenue_boxplot.png", p3, width = 10, height = 6, dpi = 300)

# 4. Correlation matrix
cat("🔗 Tạo ma trận tương quan...\n")
correlation_data <- sales_data %>%
  select(quantity, unit_price, total_sales, customer_age) %>%
  cor()

png("plots/correlation_matrix.png", width = 800, height = 600)
corrplot(correlation_data, 
         method = "color", 
         type = "upper",
         addCoef.col = "black",
         title = "Ma trận Tương quan",
         mar = c(0,0,1,0),
         tl.cex = 0.8,
         number.cex = 0.8)
dev.off()

# 5. Time series forecasting
cat("🔮 Thực hiện dự báo time series...\n")
ts_data <- daily_sales %>%
  arrange(date) %>%
  pull(total_revenue)

# Tạo time series object
ts_revenue <- ts(ts_data, frequency = 7)  # Weekly seasonality

# Fit model và forecast
arima_model <- auto.arima(ts_revenue, seasonal = TRUE)
forecast_result <- forecast(arima_model, h = 14)  # Dự báo 14 ngày

# Plot forecast
png("plots/revenue_forecast.png", width = 1200, height = 600)
plot(forecast_result, 
     main = "Dự báo Doanh thu 14 ngày tới",
     xlab = "Thời gian (tuần)", 
     ylab = "Doanh thu (VND)",
     col = "blue",
     fcol = "red",
     shaded = TRUE)
legend("topleft", 
       legend = c("Dữ liệu thực tế", "Dự báo", "Khoảng tin cậy"), 
       col = c("blue", "red", "gray"), 
       lty = c(1, 1, 1),
       cex = 0.8)
dev.off()

# Lưu dữ liệu
write_csv(sales_data, "data/advanced_sales_data.csv")

# Tạo báo cáo tóm tắt
cat("\n📊 BÁO CÁO TỔNG KẾT:\n")
cat("===================\n")

summary_stats <- sales_data %>%
  group_by(product) %>%
  summarise(
    total_revenue = sum(total_sales),
    avg_revenue = mean(total_sales),
    total_quantity = sum(quantity),
    .groups = "drop"
  ) %>%
  arrange(desc(total_revenue))

cat("Top 3 sản phẩm theo doanh thu:\n")
for(i in 1:3) {
  cat(sprintf("%d. %s: %s VND\n", 
              i, 
              summary_stats$product[i], 
              format(summary_stats$total_revenue[i], big.mark = ",")))
}

cat(sprintf("\nMô hình ARIMA: %s\n", arima_model))
cat(sprintf("Dự báo trung bình 14 ngày tới: %s VND/ngày\n", 
            format(round(mean(forecast_result$mean)), big.mark = ",")))

cat("\n✅ HOÀN THÀNH PHÂN TÍCH NÂNG CAO!\n")
cat("📁 Kết quả trong thư mục:\n")
cat("   - plots/: 5 biểu đồ chuyên nghiệp\n")
cat("   - data/: Dữ liệu chi tiết\n")
cat("\n🎉 Dự án Data Science với R thành công!\n")