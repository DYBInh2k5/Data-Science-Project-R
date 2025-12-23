# Demo nhanh với base R (không cần packages bên ngoài)

cat("🚀 DEMO NHANH - PHÂN TÍCH DỮ LIỆU VỚI R\n")
cat("=====================================\n\n")

# Tạo dữ liệu mẫu đơn giản
set.seed(123)
n <- 100

# Tạo dataset bán hàng đơn giản
sales_data <- data.frame(
  date = seq(as.Date("2024-01-01"), by = "day", length.out = n),
  product = sample(c("Laptop", "Phone", "Tablet"), n, replace = TRUE),
  quantity = sample(1:10, n, replace = TRUE),
  price = sample(c(500000, 1000000, 1500000, 2000000), n, replace = TRUE)
)

sales_data$total_sales <- sales_data$quantity * sales_data$price

cat("📊 Dữ liệu đã được tạo:\n")
cat("- Số bản ghi:", nrow(sales_data), "\n")
cat("- Khoảng thời gian:", min(sales_data$date), "đến", max(sales_data$date), "\n")
cat("- Tổng doanh thu:", format(sum(sales_data$total_sales), big.mark = ","), "VND\n\n")

# Phân tích cơ bản
cat("📈 PHÂN TÍCH CƠ BẢN:\n")
cat("===================\n")

# 1. Thống kê mô tả
cat("1. Thống kê doanh thu:\n")
cat("   - Trung bình:", format(mean(sales_data$total_sales), big.mark = ","), "VND\n")
cat("   - Trung vị:", format(median(sales_data$total_sales), big.mark = ","), "VND\n")
cat("   - Tối đa:", format(max(sales_data$total_sales), big.mark = ","), "VND\n")
cat("   - Tối thiểu:", format(min(sales_data$total_sales), big.mark = ","), "VND\n\n")

# 2. Phân tích theo sản phẩm
cat("2. Doanh thu theo sản phẩm:\n")
product_summary <- aggregate(total_sales ~ product, data = sales_data, sum)
product_summary <- product_summary[order(product_summary$total_sales, decreasing = TRUE), ]
for(i in 1:nrow(product_summary)) {
  cat("   -", product_summary$product[i], ":", 
      format(product_summary$total_sales[i], big.mark = ","), "VND\n")
}

# 3. Tạo biểu đồ đơn giản (text-based)
cat("\n3. Biểu đồ doanh thu theo sản phẩm (text):\n")
max_sales <- max(product_summary$total_sales)
for(i in 1:nrow(product_summary)) {
  product_name <- product_summary$product[i]
  sales_value <- product_summary$total_sales[i]
  bar_length <- round((sales_value / max_sales) * 20)
  bar <- paste(rep("█", bar_length), collapse = "")
  cat("   ", sprintf("%-8s", product_name), "|", bar, 
      format(sales_value, big.mark = ","), "VND\n")
}

# 4. Tạo file CSV
if (!dir.exists("data")) {
  dir.create("data")
}
write.csv(sales_data, "data/quick_sales_data.csv", row.names = FALSE)

# 5. Tạo biểu đồ PNG đơn giản
if (!dir.exists("plots")) {
  dir.create("plots")
}

png("plots/simple_barplot.png", width = 800, height = 600)
barplot(product_summary$total_sales, 
        names.arg = product_summary$product,
        main = "Doanh thu theo Sản phẩm",
        ylab = "Doanh thu (VND)",
        col = c("lightblue", "lightgreen", "lightcoral"))
dev.off()

cat("\n✅ HOÀN THÀNH!\n")
cat("📁 Kết quả:\n")
cat("   - Dữ liệu: data/quick_sales_data.csv\n")
cat("   - Biểu đồ: plots/simple_barplot.png\n")
cat("\n🎉 Demo thành công với base R!\n")