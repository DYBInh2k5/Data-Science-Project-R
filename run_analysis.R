# File chính để chạy toàn bộ dự án
# Chạy: source("run_analysis.R") trong RStudio

cat("🚀 BẮT ĐẦU DỰ ÁN PHÂN TÍCH DỮ LIỆU VỚI R\n")
cat("==========================================\n\n")

# Bước 1: Setup
cat("📦 Bước 1: Cài đặt và load packages...\n")
source("scripts/setup.R")

# Bước 2: Tạo dữ liệu
cat("\n📊 Bước 2: Tạo dữ liệu mẫu...\n")
if (!file.exists("data/sales_data.csv")) {
  source("scripts/data_generator.R")
} else {
  cat("✅ Dữ liệu đã tồn tại, bỏ qua bước tạo dữ liệu.\n")
}

# Bước 3: Phân tích cơ bản
cat("\n📈 Bước 3: Thực hiện phân tích cơ bản...\n")
source("scripts/main_analysis.R")

# Bước 4: Phân tích nâng cao
cat("\n🔬 Bước 4: Phân tích nâng cao và dự báo...\n")
source("scripts/advanced_analysis.R")

# Bước 5: Tạo dashboard tương tác
cat("\n🎯 Bước 5: Tạo dashboard tương tác...\n")
source("scripts/interactive_dashboard.R")

cat("\n🎉 HOÀN THÀNH TẤT CẢ PHÂN TÍCH!\n")
cat("=====================================\n")
cat("📁 Kết quả được lưu trong:\n")
cat("   - plots/: Các biểu đồ và visualization\n")
cat("   - reports/: Báo cáo thống kê chi tiết\n")
cat("   - data/: Dữ liệu đã xử lý\n\n")
cat("🌐 Mở các file .html trong plots/ để xem dashboard tương tác!\n")