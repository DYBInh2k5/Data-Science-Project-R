# Phân tích thống kê nâng cao và kiểm định giả thuyết

library(dplyr)
library(ggplot2)
library(readr)
library(broom)

cat("🔬 PHÂN TÍCH THỐNG KÊ NÂNG CAO\n")
cat("=============================\n\n")

# Đọc dữ liệu
sales_data <- read_csv("data/advanced_sales_data.csv", show_col_types = FALSE)

if (!dir.exists("reports")) dir.create("reports")

# 1. KIỂM ĐỊNH PHÂN PHỐI CHUẨN
cat("📊 Kiểm định phân phối chuẩn...\n")

# Shapiro-Wilk test cho doanh thu
shapiro_test <- shapiro.test(sample(sales_data$total_sales, 5000))  # Sample vì data lớn

cat("Shapiro-Wilk test cho doanh thu:\n")
cat("  W =", round(shapiro_test$statistic, 4), "\n")
cat("  p-value =", format(shapiro_test$p.value, scientific = TRUE), "\n")
cat("  Kết luận:", ifelse(shapiro_test$p.value < 0.05, 
                         "Dữ liệu KHÔNG tuân theo phân phối chuẩn", 
                         "Dữ liệu tuân theo phân phối chuẩn"), "\n\n")

# Q-Q plot
p_qq <- ggplot(sales_data, aes(sample = total_sales)) +
  stat_qq() +
  stat_qq_line(color = "red") +
  labs(
    title = "Q-Q Plot: Kiểm tra Phân phối Chuẩn",
    subtitle = "Đường đỏ: phân phối chuẩn lý thuyết",
    x = "Quantiles lý thuyết",
    y = "Quantiles mẫu"
  ) +
  theme_minimal()

ggsave("plots/qq_plot.png", p_qq, width = 8, height = 6, dpi = 300)

# 2. KIỂM ĐỊNH SO SÁNH NHÓM
cat("🔍 Kiểm định so sánh giữa các nhóm...\n")

# ANOVA: So sánh doanh thu giữa các sản phẩm
anova_product <- aov(total_sales ~ product, data = sales_data)
anova_summary <- summary(anova_product)

cat("ANOVA - So sánh doanh thu giữa các sản phẩm:\n")
print(anova_summary)

# Tukey HSD cho multiple comparisons
tukey_result <- TukeyHSD(anova_product)
cat("\nTukey HSD - Multiple Comparisons:\n")
print(tukey_result)

# Kruskal-Wallis test (non-parametric alternative)
kruskal_test <- kruskal.test(total_sales ~ product, data = sales_data)
cat("\nKruskal-Wallis test (non-parametric):\n")
cat("  Chi-squared =", round(kruskal_test$statistic, 4), "\n")
cat("  p-value =", format(kruskal_test$p.value, scientific = TRUE), "\n")

# 3. KIỂM ĐỊNH TƯƠNG QUAN
cat("\n📈 Phân tích tương quan...\n")

# Pearson correlation
cor_test_pearson <- cor.test(sales_data$quantity, sales_data$total_sales)
cat("Tương quan Pearson (Quantity vs Total Sales):\n")
cat("  r =", round(cor_test_pearson$estimate, 4), "\n")
cat("  p-value =", format(cor_test_pearson$p.value, scientific = TRUE), "\n")

# Spearman correlation (non-parametric)
cor_test_spearman <- cor.test(sales_data$quantity, sales_data$total_sales, method = "spearman")
cat("\nTương quan Spearman (non-parametric):\n")
cat("  rho =", round(cor_test_spearman$estimate, 4), "\n")
cat("  p-value =", format(cor_test_spearman$p.value, scientific = TRUE), "\n")

# 4. KIỂM ĐỊNH CHI-SQUARE
cat("\n🎯 Kiểm định Chi-square...\n")

# Tạo bảng contingency
contingency_table <- table(sales_data$product, sales_data$region)
chi_square_test <- chisq.test(contingency_table)

cat("Chi-square test (Product vs Region):\n")
cat("  Chi-squared =", round(chi_square_test$statistic, 4), "\n")
cat("  p-value =", format(chi_square_test$p.value, scientific = TRUE), "\n")
cat("  Kết luận:", ifelse(chi_square_test$p.value < 0.05,
                         "CÓ mối liên hệ giữa sản phẩm và khu vực",
                         "KHÔNG có mối liên hệ giữa sản phẩm và khu vực"), "\n")

# 5. REGRESSION ANALYSIS
cat("\n📊 Phân tích hồi quy...\n")

# Multiple linear regression
lm_model <- lm(total_sales ~ quantity + unit_price + customer_age + 
               as.factor(product) + as.factor(region), data = sales_data)

lm_summary <- summary(lm_model)
cat("Multiple Linear Regression Summary:\n")
print(lm_summary)

# Model diagnostics
p_residuals <- ggplot(data.frame(fitted = fitted(lm_model), residuals = residuals(lm_model)),
                     aes(x = fitted, y = residuals)) +
  geom_point(alpha = 0.6) +
  geom_hline(yintercept = 0, color = "red", linetype = "dashed") +
  geom_smooth(se = FALSE, color = "blue") +
  labs(
    title = "Residuals vs Fitted Values",
    subtitle = "Kiểm tra tính đồng nhất của phương sai",
    x = "Fitted Values",
    y = "Residuals"
  ) +
  theme_minimal()

ggsave("plots/regression_diagnostics.png", p_residuals, width = 10, height = 6, dpi = 300)

# 6. TIME SERIES ANALYSIS
cat("\n⏰ Phân tích chuỗi thời gian...\n")

# Aggregate daily sales
daily_sales <- sales_data %>%
  group_by(date) %>%
  summarise(total_revenue = sum(total_sales), .groups = "drop") %>%
  arrange(date)

# Augmented Dickey-Fuller test for stationarity
if(require(tseries, quietly = TRUE)) {
  adf_test <- adf.test(daily_sales$total_revenue)
  cat("Augmented Dickey-Fuller Test (Stationarity):\n")
  cat("  ADF Statistic =", round(adf_test$statistic, 4), "\n")
  cat("  p-value =", format(adf_test$p.value, scientific = TRUE), "\n")
  cat("  Kết luận:", ifelse(adf_test$p.value < 0.05,
                           "Chuỗi thời gian DỪNG (stationary)",
                           "Chuỗi thời gian KHÔNG DỪNG (non-stationary)"), "\n")
} else {
  cat("Package 'tseries' không có sẵn. Bỏ qua ADF test.\n")
}

# 7. CONFIDENCE INTERVALS
cat("\n🎯 Khoảng tin cậy...\n")

# Confidence interval cho mean revenue
mean_revenue <- mean(sales_data$total_sales)
se_revenue <- sd(sales_data$total_sales) / sqrt(nrow(sales_data))
ci_lower <- mean_revenue - 1.96 * se_revenue
ci_upper <- mean_revenue + 1.96 * se_revenue

cat("Khoảng tin cậy 95% cho doanh thu trung bình:\n")
cat("  Mean =", format(mean_revenue, big.mark = ","), "VND\n")
cat("  CI = [", format(ci_lower, big.mark = ","), ",", 
    format(ci_upper, big.mark = ","), "] VND\n")

# 8. EFFECT SIZE CALCULATIONS
cat("\n📏 Tính toán Effect Size...\n")

# Cohen's d for product comparison (Laptop vs Phone)
laptop_sales <- sales_data$total_sales[sales_data$product == "Laptop"]
phone_sales <- sales_data$total_sales[sales_data$product == "Phone"]

cohens_d <- (mean(laptop_sales) - mean(phone_sales)) / 
           sqrt(((length(laptop_sales) - 1) * var(laptop_sales) + 
                 (length(phone_sales) - 1) * var(phone_sales)) / 
                (length(laptop_sales) + length(phone_sales) - 2))

cat("Cohen's d (Laptop vs Phone):\n")
cat("  d =", round(cohens_d, 4), "\n")
cat("  Effect size:", 
    ifelse(abs(cohens_d) < 0.2, "Nhỏ",
           ifelse(abs(cohens_d) < 0.5, "Trung bình", "Lớn")), "\n")

# 9. POWER ANALYSIS
if(require(pwr, quietly = TRUE)) {
  cat("\n⚡ Power Analysis...\n")
  
  # Power analysis for t-test
  power_result <- pwr.t.test(n = length(laptop_sales), 
                            d = abs(cohens_d), 
                            sig.level = 0.05)
  
  cat("Power Analysis (t-test):\n")
  cat("  Power =", round(power_result$power, 4), "\n")
  cat("  Interpretation:", 
      ifelse(power_result$power >= 0.8, "Đủ mạnh", "Chưa đủ mạnh"), "\n")
} else {
  cat("Package 'pwr' không có sẵn. Bỏ qua Power Analysis.\n")
}

# 10. LƯU BÁO CÁO THỐNG KÊ
cat("\n💾 Lưu báo cáo thống kê...\n")

# Tạo báo cáo tổng hợp
report_content <- paste0(
  "=== BÁO CÁO PHÂN TÍCH THỐNG KÊ NÂNG CAO ===\n",
  "Ngày tạo: ", Sys.Date(), "\n\n",
  
  "1. KIỂM ĐỊNH PHÂN PHỐI CHUẨN:\n",
  "   Shapiro-Wilk W = ", round(shapiro_test$statistic, 4), "\n",
  "   p-value = ", format(shapiro_test$p.value, scientific = TRUE), "\n",
  "   Kết luận: ", ifelse(shapiro_test$p.value < 0.05, 
                        "Không tuân theo phân phối chuẩn", 
                        "Tuân theo phân phối chuẩn"), "\n\n",
  
  "2. ANOVA - SO SÁNH NHÓM:\n",
  "   F-statistic = ", round(anova_summary[[1]]$`F value`[1], 4), "\n",
  "   p-value = ", format(anova_summary[[1]]$`Pr(>F)`[1], scientific = TRUE), "\n\n",
  
  "3. TƯƠNG QUAN:\n",
  "   Pearson r = ", round(cor_test_pearson$estimate, 4), "\n",
  "   Spearman rho = ", round(cor_test_spearman$estimate, 4), "\n\n",
  
  "4. CHI-SQUARE TEST:\n",
  "   Chi-squared = ", round(chi_square_test$statistic, 4), "\n",
  "   p-value = ", format(chi_square_test$p.value, scientific = TRUE), "\n\n",
  
  "5. REGRESSION MODEL:\n",
  "   R-squared = ", round(lm_summary$r.squared, 4), "\n",
  "   Adjusted R-squared = ", round(lm_summary$adj.r.squared, 4), "\n\n",
  
  "6. EFFECT SIZE:\n",
  "   Cohen's d (Laptop vs Phone) = ", round(cohens_d, 4), "\n\n",
  
  "7. KHOẢNG TIN CẬY 95%:\n",
  "   Doanh thu TB = [", format(ci_lower, big.mark = ","), 
  ", ", format(ci_upper, big.mark = ","), "] VND\n"
)

writeLines(report_content, "reports/statistical_analysis_report.txt")

# Lưu detailed results
statistical_results <- list(
  shapiro_test = shapiro_test,
  anova_summary = anova_summary,
  tukey_result = tukey_result,
  correlation_pearson = cor_test_pearson,
  correlation_spearman = cor_test_spearman,
  chi_square_test = chi_square_test,
  regression_model = lm_summary,
  cohens_d = cohens_d
)

saveRDS(statistical_results, "reports/statistical_results.rds")

cat("\n✅ PHÂN TÍCH THỐNG KÊ HOÀN THÀNH!\n")
cat("📁 Kết quả:\n")
cat("   - Báo cáo: reports/statistical_analysis_report.txt\n")
cat("   - Chi tiết: reports/statistical_results.rds\n")
cat("   - Biểu đồ: plots/qq_plot.png, plots/regression_diagnostics.png\n")
cat("\n🔬 Tất cả kiểm định thống kê đã hoàn thành!\n")