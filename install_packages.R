# Cài đặt packages từng cái một để tránh timeout

cat("📦 Cài đặt packages cho dự án Data Science...\n")

# Danh sách packages cần thiết (ưu tiên)
essential_packages <- c(
  "ggplot2",      # Visualization cơ bản
  "dplyr",        # Data manipulation
  "readr",        # Đọc dữ liệu
  "lubridate"     # Xử lý ngày tháng
)

advanced_packages <- c(
  "tidyverse",    # Bộ công cụ hoàn chỉnh
  "forecast",     # Time series forecasting
  "corrplot",     # Correlation plots
  "plotly"        # Interactive plots
)

# Hàm cài đặt an toàn
safe_install <- function(package) {
  cat("Đang cài đặt", package, "...\n")
  tryCatch({
    if (!require(package, character.only = TRUE, quietly = TRUE)) {
      install.packages(package, dependencies = TRUE, quiet = TRUE)
      library(package, character.only = TRUE)
      cat("✅", package, "đã cài đặt thành công\n")
    } else {
      cat("✅", package, "đã có sẵn\n")
    }
  }, error = function(e) {
    cat("❌ Lỗi khi cài đặt", package, ":", e$message, "\n")
  })
}

# Cài đặt packages cơ bản trước
cat("\n=== CÀI ĐẶT PACKAGES CƠ BẢN ===\n")
for(pkg in essential_packages) {
  safe_install(pkg)
}

cat("\n=== CÀI ĐẶT PACKAGES NÂNG CAO ===\n")
for(pkg in advanced_packages) {
  safe_install(pkg)
}

cat("\n🎉 Hoàn thành cài đặt packages!\n")