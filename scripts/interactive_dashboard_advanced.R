# Dashboard tương tác nâng cao với Shiny-style plots

library(plotly)
library(dplyr)
library(readr)
library(htmlwidgets)

cat("🎯 TẠO DASHBOARD TƯƠNG TÁC NÂNG CAO\n")
cat("==================================\n\n")

# Đọc dữ liệu
sales_data <- read_csv("data/advanced_sales_data.csv", show_col_types = FALSE)

if (!dir.exists("dashboard")) dir.create("dashboard")

# 1. MULTI-DIMENSIONAL ANALYSIS
cat("📊 Tạo biểu đồ đa chiều...\n")

# 3D Scatter plot
scatter_3d <- plot_ly(
  sales_data, 
  x = ~quantity, 
  y = ~unit_price, 
  z = ~customer_age,
  color = ~product,
  size = ~total_sales,
  type = 'scatter3d',
  mode = 'markers',
  text = ~paste(
    "Sản phẩm:", product,
    "<br>Khu vực:", region,
    "<br>Doanh thu:", format(total_sales, big.mark = ","),
    "<br>Ngày:", date
  ),
  hovertemplate = "%{text}<extra></extra>"
) %>%
  layout(
    title = "Phân tích 3D: Số lượng - Giá - Tuổi khách hàng",
    scene = list(
      xaxis = list(title = "Số lượng"),
      yaxis = list(title = "Giá đơn vị (VND)"),
      zaxis = list(title = "Tuổi khách hàng")
    )
  )

saveWidget(scatter_3d, "dashboard/3d_analysis.html")

# 2. TIME SERIES DASHBOARD với multiple metrics
cat("📈 Tạo dashboard time series...\n")

daily_metrics <- sales_data %>%
  group_by(date) %>%
  summarise(
    total_revenue = sum(total_sales),
    total_quantity = sum(quantity),
    avg_order_value = mean(total_sales),
    unique_customers = n_distinct(paste(customer_age, customer_gender)),
    .groups = "drop"
  )

# Subplot với multiple metrics
fig1 <- plot_ly(daily_metrics, x = ~date, y = ~total_revenue, 
                type = 'scatter', mode = 'lines', name = 'Doanh thu')
fig2 <- plot_ly(daily_metrics, x = ~date, y = ~total_quantity, 
                type = 'scatter', mode = 'lines', name = 'Số lượng')
fig3 <- plot_ly(daily_metrics, x = ~date, y = ~avg_order_value, 
                type = 'scatter', mode = 'lines', name = 'Giá trị TB')
fig4 <- plot_ly(daily_metrics, x = ~date, y = ~unique_customers, 
                type = 'scatter', mode = 'lines', name = 'Khách hàng')

multi_metrics <- subplot(fig1, fig2, fig3, fig4, 
                        nrows = 2, 
                        subplot_titles = c("Doanh thu", "Số lượng bán", 
                                         "Giá trị trung bình", "Số khách hàng")) %>%
  layout(
    title = "Dashboard Metrics Theo Thời gian",
    showlegend = FALSE
  )

saveWidget(multi_metrics, "dashboard/metrics_dashboard.html")

# 3. INTERACTIVE HEATMAP với drill-down
cat("🔥 Tạo heatmap tương tác...\n")

# Heatmap theo giờ trong ngày và ngày trong tuần
sales_data_time <- sales_data %>%
  mutate(
    weekday = lubridate::wday(date, label = TRUE),
    hour = sample(8:20, n(), replace = TRUE)  # Giả lập giờ bán hàng
  ) %>%
  group_by(weekday, hour) %>%
  summarise(
    total_sales = sum(total_sales),
    count = n(),
    .groups = "drop"
  )

heatmap_interactive <- plot_ly(
  sales_data_time,
  x = ~hour,
  y = ~weekday,
  z = ~total_sales,
  type = "heatmap",
  colorscale = "Viridis",
  text = ~paste("Giờ:", hour, 
                "<br>Thứ:", weekday,
                "<br>Doanh thu:", format(total_sales, big.mark = ","),
                "<br>Số giao dịch:", count),
  hovertemplate = "%{text}<extra></extra>"
) %>%
  layout(
    title = "Heatmap Doanh thu theo Giờ và Ngày trong tuần",
    xaxis = list(title = "Giờ trong ngày"),
    yaxis = list(title = "Ngày trong tuần")
  )

saveWidget(heatmap_interactive, "dashboard/sales_heatmap.html")

# 4. PRODUCT PERFORMANCE DASHBOARD
cat("🏆 Tạo dashboard hiệu suất sản phẩm...\n")

product_performance <- sales_data %>%
  group_by(product, region) %>%
  summarise(
    total_revenue = sum(total_sales),
    total_quantity = sum(quantity),
    avg_price = mean(unit_price),
    profit_margin = (avg_price - avg_price * 0.7) / avg_price * 100,  # Giả lập
    .groups = "drop"
  )

# Bubble chart
bubble_chart <- plot_ly(
  product_performance,
  x = ~total_quantity,
  y = ~total_revenue,
  size = ~profit_margin,
  color = ~product,
  text = ~paste(
    "Sản phẩm:", product,
    "<br>Khu vực:", region,
    "<br>Doanh thu:", format(total_revenue, big.mark = ","),
    "<br>Số lượng:", total_quantity,
    "<br>Lợi nhuận:", round(profit_margin, 1), "%"
  ),
  hovertemplate = "%{text}<extra></extra>",
  type = 'scatter',
  mode = 'markers'
) %>%
  layout(
    title = "Hiệu suất Sản phẩm (Bubble Chart)",
    xaxis = list(title = "Tổng số lượng bán"),
    yaxis = list(title = "Tổng doanh thu (VND)")
  )

saveWidget(bubble_chart, "dashboard/product_performance.html")

# 5. CUSTOMER ANALYSIS DASHBOARD
cat("👥 Tạo dashboard phân tích khách hàng...\n")

customer_analysis <- sales_data %>%
  mutate(age_group = cut(customer_age, 
                        breaks = c(0, 25, 35, 45, 55, 100),
                        labels = c("18-25", "26-35", "36-45", "46-55", "55+"))) %>%
  group_by(age_group, customer_gender, product) %>%
  summarise(
    avg_spending = mean(total_sales),
    total_customers = n(),
    .groups = "drop"
  )

# Sunburst chart
sunburst_data <- customer_analysis %>%
  mutate(
    ids = paste(age_group, customer_gender, product, sep = " - "),
    parents = paste(age_group, customer_gender, sep = " - "),
    values = total_customers
  )

# Thêm parent levels
parent_data <- customer_analysis %>%
  group_by(age_group, customer_gender) %>%
  summarise(values = sum(total_customers), .groups = "drop") %>%
  mutate(
    ids = paste(age_group, customer_gender, sep = " - "),
    parents = age_group
  )

root_data <- customer_analysis %>%
  group_by(age_group) %>%
  summarise(values = sum(total_customers), .groups = "drop") %>%
  mutate(
    ids = age_group,
    parents = ""
  )

all_sunburst <- bind_rows(
  root_data,
  parent_data,
  sunburst_data %>% select(ids, parents, values)
)

sunburst_chart <- plot_ly(
  all_sunburst,
  ids = ~ids,
  labels = ~ids,
  parents = ~parents,
  values = ~values,
  type = "sunburst",
  branchvalues = "total"
) %>%
  layout(
    title = "Phân tích Khách hàng theo Nhóm tuổi - Giới tính - Sản phẩm"
  )

saveWidget(sunburst_chart, "dashboard/customer_sunburst.html")

# 6. FINANCIAL KPI DASHBOARD
cat("💰 Tạo dashboard KPI tài chính...\n")

# Tính toán KPIs
monthly_kpi <- sales_data %>%
  mutate(month_year = format(date, "%Y-%m")) %>%
  group_by(month_year) %>%
  summarise(
    revenue = sum(total_sales),
    transactions = n(),
    avg_transaction = mean(total_sales),
    .groups = "drop"
  ) %>%
  mutate(
    revenue_growth = (revenue / lag(revenue) - 1) * 100,
    transaction_growth = (transactions / lag(transactions) - 1) * 100
  )

# Gauge charts cho KPIs hiện tại
current_month <- monthly_kpi %>% slice_tail(n = 1)

gauge_revenue <- plot_ly(
  domain = list(x = c(0, 1), y = c(0, 1)),
  value = current_month$revenue / 1e9,  # Tỷ VND
  title = list(text = "Doanh thu (Tỷ VND)"),
  type = "indicator",
  mode = "gauge+number",
  gauge = list(
    axis = list(range = list(NULL, 50)),
    bar = list(color = "darkblue"),
    steps = list(
      list(range = c(0, 25), color = "lightgray"),
      list(range = c(25, 40), color = "gray")
    ),
    threshold = list(
      line = list(color = "red", width = 4),
      thickness = 0.75,
      value = 45
    )
  )
)

saveWidget(gauge_revenue, "dashboard/revenue_gauge.html")

# 7. MAIN DASHBOARD INDEX
cat("🏠 Tạo trang chủ dashboard...\n")

dashboard_index <- paste0('
<!DOCTYPE html>
<html>
<head>
    <title>Data Science Dashboard - R Project</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background: #f5f5f5; }
        .header { text-align: center; background: #2c3e50; color: white; padding: 20px; border-radius: 10px; }
        .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 20px; margin-top: 20px; }
        .card { background: white; padding: 20px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .card h3 { color: #2c3e50; margin-top: 0; }
        .card a { display: inline-block; background: #3498db; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; margin-top: 10px; }
        .card a:hover { background: #2980b9; }
        .stats { display: flex; justify-content: space-around; margin: 20px 0; }
        .stat { text-align: center; }
        .stat-number { font-size: 2em; font-weight: bold; color: #e74c3c; }
        .stat-label { color: #7f8c8d; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🚀 Data Science Dashboard</h1>
        <p>Dự án Phân tích Dữ liệu với R - Phiên bản Nâng cao</p>
    </div>
    
    <div class="stats">
        <div class="stat">
            <div class="stat-number">', format(sum(sales_data$total_sales)/1e9, digits=3), '</div>
            <div class="stat-label">Tỷ VND Doanh thu</div>
        </div>
        <div class="stat">
            <div class="stat-number">', nrow(sales_data), '</div>
            <div class="stat-label">Giao dịch</div>
        </div>
        <div class="stat">
            <div class="stat-number">', length(unique(sales_data$product)), '</div>
            <div class="stat-label">Sản phẩm</div>
        </div>
        <div class="stat">
            <div class="stat-number">', length(unique(sales_data$region)), '</div>
            <div class="stat-label">Khu vực</div>
        </div>
    </div>

    <div class="grid">
        <div class="card">
            <h3>📊 Phân tích 3D</h3>
            <p>Khám phá mối quan hệ đa chiều giữa số lượng, giá cả và độ tuổi khách hàng</p>
            <a href="3d_analysis.html">Xem Dashboard 3D</a>
        </div>
        
        <div class="card">
            <h3>📈 Metrics Dashboard</h3>
            <p>Theo dõi các chỉ số quan trọng theo thời gian thực</p>
            <a href="metrics_dashboard.html">Xem Metrics</a>
        </div>
        
        <div class="card">
            <h3>🔥 Sales Heatmap</h3>
            <p>Phân tích doanh số theo giờ và ngày trong tuần</p>
            <a href="sales_heatmap.html">Xem Heatmap</a>
        </div>
        
        <div class="card">
            <h3>🏆 Product Performance</h3>
            <p>Đánh giá hiệu suất sản phẩm với bubble chart tương tác</p>
            <a href="product_performance.html">Xem Performance</a>
        </div>
        
        <div class="card">
            <h3>👥 Customer Analysis</h3>
            <p>Phân tích khách hàng với sunburst chart</p>
            <a href="customer_sunburst.html">Xem Customer Analysis</a>
        </div>
        
        <div class="card">
            <h3>💰 Revenue KPI</h3>
            <p>Gauge dashboard cho các KPI tài chính</p>
            <a href="revenue_gauge.html">Xem KPI Dashboard</a>
        </div>
    </div>
    
    <div style="text-align: center; margin-top: 40px; color: #7f8c8d;">
        <p>🎉 Được tạo bởi R và Plotly | Data Science Project 2024</p>
    </div>
</body>
</html>')

writeLines(dashboard_index, "dashboard/index.html")

cat("\n✅ DASHBOARD TƯƠNG TÁC HOÀN THÀNH!\n")
cat("🌐 Mở file dashboard/index.html để xem toàn bộ dashboard\n")
cat("📁 Các dashboard components:\n")
cat("   - 3D Analysis\n")
cat("   - Multi-metrics Dashboard\n") 
cat("   - Interactive Heatmap\n")
cat("   - Product Performance Bubble Chart\n")
cat("   - Customer Sunburst Chart\n")
cat("   - Financial KPI Gauges\n")
cat("\n🎯 Dashboard sẵn sàng cho presentation!\n")