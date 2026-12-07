# IT ASSET MANAGEMENT SYSTEM

Hệ thống Quản lý Tài sản & Bản quyền CNTT Doanh nghiệp tập trung, bao gồm **Website nội bộ LAN**, **Ứng dụng Windows Desktop (`Setup.exe`)**, **Central REST API** và **Cơ sở dữ liệu PostgreSQL**.

---

## 1. Kiến trúc & Công nghệ

- **Monorepo**: npm Workspaces (`apps/api`, `apps/web`, `apps/desktop`, `packages/shared`)
- **Frontend Website**: React 18 + TypeScript + Vite + Tailwind CSS + Recharts (Light/Dark Mode, Full HD & 2K)
- **Desktop Application**: Electron 33 + `electron-updater` + NSIS Installer (`Setup.exe` cho Windows 10/11)
- **Backend API**: Node.js + Express + TypeScript + Zod + JWT Session Management + RBAC
- **Database & ORM**: PostgreSQL 16 + Prisma ORM (21 bảng quan hệ, Index tối ưu, Soft Delete bảo toàn lịch sử)
- **Triển khai**: Docker Compose & Windows LAN Scripts

---

## 2. Cấu trúc Thư mục Dự án

```text
it-asset-management/
  apps/
    api/          # Backend REST API (Express + Prisma + RBAC + Excel/PDF + Backup)
    web/          # Giao diện Website quản trị CNTT (15 phân hệ tiếng Việt)
    desktop/      # Ứng dụng Windows Electron & cấu hình đóng gói Setup.exe
  packages/
    shared/       # Hằng số nghiệp vụ, mã quyền RBAC và kiểu dữ liệu dùng chung
  database/       # Prisma Schema (schema.prisma), Migrations & Seed dữ liệu chuẩn
  docker/         # Dockerfile cho API, Web và cấu hình Nginx Reverse Proxy
  docs/           # Tài liệu Kiến trúc (ARCHITECTURE.md) & Triển khai LAN (DEPLOYMENT_LAN.md)
  scripts/        # Script mở Firewall LAN, khởi động dịch vụ, Sao lưu & Phục hồi DB
  storage/        # Lưu trữ file đính kèm chứng từ bản quyền & bản sao lưu .sql
  docker-compose.yml
  package.json
  .env.example
```

---

## 3. Tài khoản Mặc định theo 4 Vai trò Phân quyền

| Vai trò | Username | Mật khẩu mặc định | Phạm vi quyền hạn |
| :--- | :--- | :--- | :--- |
| **ADMIN** | `admin` | `Admin@123` | Toàn quyền hệ thống, quản lý tài khoản, phân quyền, sao lưu & phục hồi DB |
| **IT STAFF** | `itstaff` | `ItStaff@123` | Thêm/sửa thiết bị, nhân viên, bản quyền, cấp phát/thu hồi, Import/Export báo cáo |
| **MANAGER** | `manager` | `Manager@123` | Xem Dashboard tổng quan, xem danh sách thiết bị & xuất báo cáo (không sửa/xóa) |
| **VIEWER** | `viewer` | `Viewer@123` | Chỉ xem tra cứu các thông tin tài sản được cấp quyền |

> Khuyến nghị: Đổi mật khẩu mặc định ngay sau lần đăng nhập đầu tiên trong môi trường doanh nghiệp thực tế.

---

## 4. Sử dụng Nhanh (Tích hợp sẵn CSDL Nhúng — Không cần cài PostgreSQL)

### Cách 1: Cài đặt trực tiếp bằng `IT-Asset-Management-Setup.exe` (Khuyên dùng)
- Copy duy nhất file **`IT-Asset-Management-Setup.exe`** sang bất kỳ máy tính Windows 10/11 nào và chạy cài đặt (không cần cài Node.js, không cần cài PostgreSQL, không cần quyền Admin).
- Hỗ trợ **2 chế độ ngay tại màn hình Đăng nhập**:
  1. **Offline / Làm Máy chủ LAN**: Chạy độc lập 100% Offline trên máy cá nhân, đồng thời tự động phát mạng LAN cổng `3000` (Web) và `4000` (App Desktop) cho đồng nghiệp vào chung.
  2. **Kết nối Máy chủ LAN khác**: Nhập IP của máy chủ trong công ty (ví dụ `http://192.168.1.90:4000`) để làm việc chung dữ liệu.

### Cách 2: Chạy hoặc Đóng gói từ Mã nguồn (trên máy có Node.js)
```powershell
# Chạy ngay Máy chủ Offline & LAN (tự khởi tạo CSDL nhúng PGlite):
.\CHAY_MAY_CHU_LAN.bat

# Hoặc tự đóng gói lại bộ cài IT-Asset-Management-Setup.exe mới:
.\DONG_GOI_BO_CAI_SETUP_EXE.bat
```

Xem chi tiết hướng dẫn sử dụng Offline, chia sẻ mạng LAN và Sao lưu/Phục hồi tại [docs/DEPLOYMENT_LAN.md](./docs/DEPLOYMENT_LAN.md).
