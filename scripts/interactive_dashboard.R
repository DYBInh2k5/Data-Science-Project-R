# Tạo dashboard tương tác với Plotly

source("scripts/setup.R")

# Đọc dữ liệu
if (!file.exists("data/sales_data.csv")) {
  source("scripts/data_generator.R")
}

sales_data <- read_csv("data/sales_data.csv", show_col_types = FALSE)

cat("🎯 Tạo dashboard tương tác...\n")

# 1. Interactive Time Series Plot
monthly_sales <- sales_data %>%
  group_by(year_month = floor_date(date, "month")) %>%
  summarise(
    total_revenue = sum(total_sales),
    total_quantity = sum(quantity),
    .groups = "drop"
  )

interactive_ts <- plot_ly(monthly_sales, x = ~year_month, y = ~total_revenue, 
                         type = 'scatter', mode = 'lines+markers',
                         line = list(color = 'blue', width = 3),
                         marker = list(color = 'red', size = 8)) %>%
  layout(
    title = "Xu hướng Doanh thu Tương tác",
    xaxis = list(title = "Tháng"),
    yaxis = list(title = "Doanh thu (VND)"),
    hovermode = 'x'
  )

# Lưu interactive plot
htmlwidgets::saveWidget(interactive_ts, "plots/interactive_revenue_trend.html")

# 2. Interactive Scatter Plot - Quantity vs Price
scatter_plot <- plot_ly(sales_data, x = ~quantity, y = ~unit_price, 
                       color = ~product, size = ~total_sales,
                       type = 'scatter', mode = 'markers',
                       text = ~paste("Sản phẩm:", product, 
                                   "<br>Khu vực:", region,
                                   "<br>Doanh thu:", format(total_sales, big.mark = ","))) %>%
  layout(
    title = "Mối quan hệ Số lượng - Giá bán theo Sản phẩm",
    xaxis = list(title = "Số lượng"),
    yaxis = list(title = "Giá đơn vị (VND)")
  )

htmlwidgets::saveWidget(scatter_plot, "plots/interactive_scatter.html")

# 3. Interactive Bar Chart - Revenue by Region
region_revenue <- sales_data %>%
  group_by(region) %>%
  summarise(total_revenue = sum(total_sales), .groups = "drop") %>%
  arrange(desc(total_revenue))

bar_chart <- plot_ly(region_revenue, x = ~region, y = ~total_revenue,
                    type = 'bar', 
                    marker = list(color = c('#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4', '#FFEAA7'))) %>%
  layout(
    title = "Doanh thu theo Khu vực (Tương tác)",
    xaxis = list(title = "Khu vực"),
    yaxis = list(title = "Tổng doanh thu (VND)")
  )

htmlwidgets::saveWidget(bar_chart, "plots/interactive_region_revenue.html")

# 4. Heatmap - Sales by Product and Region
heatmap_data <- sales_data %>%
  group_by(product, region) %>%
  summarise(total_sales = sum(total_sales), .groups = "drop") %>%
  pivot_wider(names_from = region, values_from = total_sales, values_fill = 0)

# Chuyển đổi để tạo heatmap
heatmap_matrix <- as.matrix(heatmap_data[,-1])
rownames(heatmap_matrix) <- heatmap_data$product

heatmap_plot <- plot_ly(
  z = ~heatmap_matrix,
  x = ~colnames(heatmap_matrix),
  y = ~rownames(heatmap_matrix),
  type = "heatmap",
  colorscale = "Viridis"
) %>%
  layout(
    title = "Heatmap: Doanh thu theo Sản phẩm và Khu vực",
    xaxis = list(title = "Khu vực"),
    yaxis = list(title = "Sản phẩm")
  )

htmlwidgets::saveWidget(heatmap_plot, "plots/interactive_heatmap.html")

cat("✅ Dashboard tương tác đã được tạo!\n")
cat("🌐 Mở các file HTML trong thư mục 'plots/' bằng trình duyệt để xem:\n")
cat("   - interactive_revenue_trend.html\n")
cat("   - interactive_scatter.html\n")
cat("   - interactive_region_revenue.html\n")
cat("   - interactive_heatmap.html\n")