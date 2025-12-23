# Machine Learning cho dự báo và phân loại khách hàng

# Cài đặt packages ML nếu cần
ml_packages <- c("randomForest", "caret", "cluster", "factoextra", "e1071")

for(pkg in ml_packages) {
  if (!require(pkg, character.only = TRUE, quietly = TRUE)) {
    install.packages(pkg, dependencies = TRUE, quiet = TRUE)
    library(pkg, character.only = TRUE)
  }
}

library(dplyr)
library(ggplot2)
library(readr)

cat("🤖 MACHINE LEARNING ANALYSIS\n")
cat("============================\n\n")

# Đọc dữ liệu
sales_data <- read_csv("data/advanced_sales_data.csv", show_col_types = FALSE)

# 1. CUSTOMER SEGMENTATION với K-Means
cat("👥 Phân khúc khách hàng với K-Means...\n")

# Chuẩn bị dữ liệu cho clustering
customer_features <- sales_data %>%
  group_by(customer_age, customer_gender) %>%
  summarise(
    total_spent = sum(total_sales),
    avg_order_value = mean(total_sales),
    purchase_frequency = n(),
    preferred_product = names(sort(table(product), decreasing = TRUE))[1],
    .groups = "drop"
  ) %>%
  mutate(
    gender_numeric = ifelse(customer_gender == "Nam", 1, 0),
    age_group = cut(customer_age, breaks = c(0, 30, 45, 60, 100), 
                   labels = c("Young", "Adult", "Middle", "Senior"))
  )

# Chuẩn hóa dữ liệu cho clustering
cluster_data <- customer_features %>%
  select(customer_age, total_spent, avg_order_value, purchase_frequency, gender_numeric) %>%
  scale()

# Tìm số cluster tối ưu
set.seed(123)
wss <- sapply(1:8, function(k) {
  kmeans(cluster_data, k, nstart = 10)$tot.withinss
})

# K-means với 4 clusters
kmeans_result <- kmeans(cluster_data, centers = 4, nstart = 25)
customer_features$cluster <- as.factor(kmeans_result$cluster)

# Visualize clusters
p_cluster <- ggplot(customer_features, aes(x = customer_age, y = total_spent, color = cluster)) +
  geom_point(size = 3, alpha = 0.7) +
  scale_y_continuous(labels = scales::comma_format()) +
  labs(
    title = "Phân khúc Khách hàng (K-Means Clustering)",
    subtitle = "4 nhóm khách hàng dựa trên tuổi và chi tiêu",
    x = "Tuổi",
    y = "Tổng chi tiêu (VND)",
    color = "Nhóm KH"
  ) +
  theme_minimal() +
  theme(plot.title = element_text(size = 14, face = "bold"))

ggsave("plots/customer_segmentation.png", p_cluster, width = 10, height = 6, dpi = 300)

# Phân tích từng cluster
cluster_summary <- customer_features %>%
  group_by(cluster) %>%
  summarise(
    count = n(),
    avg_age = round(mean(customer_age), 1),
    avg_spent = round(mean(total_spent)),
    avg_frequency = round(mean(purchase_frequency), 1),
    dominant_gender = names(sort(table(customer_gender), decreasing = TRUE))[1],
    .groups = "drop"
  )

cat("📊 Thông tin các nhóm khách hàng:\n")
print(cluster_summary)

# 2. SALES PREDICTION với Random Forest
cat("\n🌲 Dự báo doanh số với Random Forest...\n")

# Chuẩn bị features cho prediction
ml_data <- sales_data %>%
  mutate(
    day_of_week = lubridate::wday(date),
    month = lubridate::month(date),
    day_of_month = lubridate::mday(date),
    is_weekend = ifelse(day_of_week %in% c(1, 7), 1, 0),
    product_encoded = as.numeric(as.factor(product)),
    region_encoded = as.numeric(as.factor(region)),
    gender_encoded = ifelse(customer_gender == "Nam", 1, 0)
  ) %>%
  select(quantity, unit_price, customer_age, day_of_week, month, 
         is_weekend, product_encoded, region_encoded, gender_encoded, total_sales)

# Split data
set.seed(123)
train_indices <- sample(1:nrow(ml_data), 0.8 * nrow(ml_data))
train_data <- ml_data[train_indices, ]
test_data <- ml_data[-train_indices, ]

# Train Random Forest model
rf_model <- randomForest(total_sales ~ . - total_sales, 
                        data = train_data, 
                        ntree = 100, 
                        importance = TRUE)

# Predictions
predictions <- predict(rf_model, test_data)
actual <- test_data$total_sales

# Model evaluation
rmse <- sqrt(mean((predictions - actual)^2))
mae <- mean(abs(predictions - actual))
r_squared <- cor(predictions, actual)^2

cat(sprintf("📈 Kết quả mô hình Random Forest:\n"))
cat(sprintf("   - RMSE: %s VND\n", format(round(rmse), big.mark = ",")))
cat(sprintf("   - MAE: %s VND\n", format(round(mae), big.mark = ",")))
cat(sprintf("   - R²: %.3f\n", r_squared))

# Feature importance plot
importance_data <- data.frame(
  feature = rownames(importance(rf_model)),
  importance = importance(rf_model)[, 1]
) %>%
  arrange(desc(importance))

p_importance <- ggplot(importance_data, aes(x = reorder(feature, importance), y = importance)) +
  geom_col(fill = "steelblue", alpha = 0.8) +
  coord_flip() +
  labs(
    title = "Tầm quan trọng của các Yếu tố (Random Forest)",
    subtitle = "Ảnh hưởng đến dự báo doanh số",
    x = "Yếu tố",
    y = "Mức độ quan trọng"
  ) +
  theme_minimal() +
  theme(plot.title = element_text(size = 14, face = "bold"))

ggsave("plots/feature_importance.png", p_importance, width = 10, height = 6, dpi = 300)

# Prediction vs Actual plot
pred_comparison <- data.frame(
  actual = actual,
  predicted = predictions
)

p_pred <- ggplot(pred_comparison, aes(x = actual, y = predicted)) +
  geom_point(alpha = 0.6, color = "steelblue") +
  geom_abline(intercept = 0, slope = 1, color = "red", linetype = "dashed") +
  scale_x_continuous(labels = scales::comma_format()) +
  scale_y_continuous(labels = scales::comma_format()) +
  labs(
    title = "Dự báo vs Thực tế (Random Forest)",
    subtitle = sprintf("R² = %.3f", r_squared),
    x = "Doanh số thực tế (VND)",
    y = "Doanh số dự báo (VND)"
  ) +
  theme_minimal() +
  theme(plot.title = element_text(size = 14, face = "bold"))

ggsave("plots/prediction_accuracy.png", p_pred, width = 8, height = 6, dpi = 300)

# 3. ANOMALY DETECTION
cat("\n🚨 Phát hiện bất thường trong dữ liệu...\n")

# Sử dụng IQR method để tìm outliers
detect_outliers <- function(x) {
  Q1 <- quantile(x, 0.25)
  Q3 <- quantile(x, 0.75)
  IQR <- Q3 - Q1
  lower <- Q1 - 1.5 * IQR
  upper <- Q3 + 1.5 * IQR
  return(x < lower | x > upper)
}

anomalies <- sales_data %>%
  mutate(
    is_outlier_sales = detect_outliers(total_sales),
    is_outlier_quantity = detect_outliers(quantity)
  ) %>%
  filter(is_outlier_sales | is_outlier_quantity)

cat(sprintf("🔍 Phát hiện %d giao dịch bất thường\n", nrow(anomalies)))

if(nrow(anomalies) > 0) {
  p_anomaly <- ggplot(sales_data, aes(x = date, y = total_sales)) +
    geom_point(alpha = 0.6, color = "gray") +
    geom_point(data = anomalies, aes(x = date, y = total_sales), 
               color = "red", size = 2) +
    scale_y_continuous(labels = scales::comma_format()) +
    labs(
      title = "Phát hiện Giao dịch Bất thường",
      subtitle = "Điểm đỏ: giao dịch có giá trị bất thường",
      x = "Ngày",
      y = "Doanh số (VND)"
    ) +
    theme_minimal() +
    theme(plot.title = element_text(size = 14, face = "bold"))
  
  ggsave("plots/anomaly_detection.png", p_anomaly, width = 12, height = 6, dpi = 300)
}

# Lưu kết quả ML
write_csv(customer_features, "data/customer_segments.csv")
write_csv(anomalies, "data/anomalous_transactions.csv")

# Lưu model (simplified)
saveRDS(rf_model, "data/sales_prediction_model.rds")

cat("\n✅ MACHINE LEARNING HOÀN THÀNH!\n")
cat("📁 Kết quả:\n")
cat("   - Customer segmentation: 4 nhóm khách hàng\n")
cat("   - Sales prediction model: R² =", round(r_squared, 3), "\n")
cat("   - Anomaly detection:", nrow(anomalies), "giao dịch bất thường\n")
cat("   - Models saved in data/ folder\n")