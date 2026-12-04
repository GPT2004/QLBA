# EHR System – Hệ thống quản lý bệnh án điện tử

Ứng dụng web quản lý **hồ sơ bệnh án điện tử (Electronic Health Records)** cho phòng khám. Hệ thống kết nối bệnh nhân, bác sĩ và quản trị viên trên một nền tảng: đặt lịch hẹn, ghi nhận bệnh án, xét nghiệm và đơn thuốc.

## Tính năng

### Bệnh nhân
- Đăng ký, đăng nhập, đổi mật khẩu
- Đặt lịch hẹn và liên hệ bác sĩ, theo dõi trạng thái lịch hẹn
- Xem hồ sơ sức khỏe: bệnh án, kết quả xét nghiệm, đơn thuốc

### Bác sĩ
- Dashboard tổng quan lịch hẹn và bệnh nhân trong ngày
- Quản lý danh sách bệnh nhân
- Tạo và cập nhật bệnh án
- Chỉ định và nhập kết quả xét nghiệm
- Kê đơn thuốc

### Quản trị viên
- Quản lý người dùng và bác sĩ
- Theo dõi hoạt động và nhật ký hệ thống
- Báo cáo thống kê, cấu hình hệ thống

### Bảo mật
- Xác thực bằng **JWT**, mật khẩu băm bằng **bcrypt**
- Phân quyền theo vai trò: `patient`, `doctor`, `admin`
- Kiểm tra dữ liệu đầu vào bằng `express-validator` và `Joi`

## Công nghệ

| Phần | Công nghệ |
|---|---|
| Frontend | React, React Router, Ant Design, Tailwind CSS, Axios, React Icons |
| Backend | Node.js, Express, Sequelize ORM, JWT, bcrypt, Multer |
| Cơ sở dữ liệu | PostgreSQL |

## Mô hình dữ liệu

Các bảng chính (Sequelize models trong `backend/models/`):

`User` · `Patient` · `Doctor` · `Appointment` · `MedicalRecord` · `MedicalHistory` · `VitalSigns` · `LabTest` · `Prescription` · `PatientDocument` · `Activity` · `SystemLog` · `SystemSettings` · `UserPreference`

## REST API

Backend chạy tại `http://localhost:5000/api`. Các nhóm endpoint:

| Nhóm | Mô tả |
|---|---|
| `/auth` | Đăng ký, đăng nhập |
| `/patients` | Thông tin bệnh nhân |
| `/doctors`, `/doctor` | Thông tin và dashboard bác sĩ |
| `/appointments` | Lịch hẹn |
| `/medical-records` | Bệnh án |
| `/lab-tests` | Xét nghiệm |
| `/prescriptions` | Đơn thuốc |
| `/preferences` | Cài đặt người dùng |
| `/admin` | Quản trị hệ thống |

## Cài đặt và chạy

**Yêu cầu:** Node.js ≥ 16, PostgreSQL

### 1. Cơ sở dữ liệu
Tạo database PostgreSQL. Có thể import sẵn schema và dữ liệu mẫu từ `db.sql` hoặc `backend/init-db.sql`. Khi khởi động, backend cũng tự đồng bộ các bảng bằng Sequelize.

### 2. Backend
```bash
cd backend
npm install
```

Tạo file `backend/.env`:
```
PORT=5000
DB_HOST=localhost
DB_PORT=5432
DB_NAME=qlba
DB_USER=postgres
DB_PASSWORD=your_password
JWT_SECRET=your_secret
JWT_EXPIRE=7d
CORS_ORIGIN=http://localhost:3000
```

```bash
npm run seed     # (tùy chọn) tạo dữ liệu mẫu
npm run dev
```

### 3. Frontend
```bash
cd frontend
npm install
npm start
```

Mở `http://localhost:3000`.

## Cấu trúc thư mục

```
├── backend/
│   ├── config/         # Kết nối PostgreSQL (Sequelize)
│   ├── controllers/
│   ├── middleware/     # Xác thực JWT, phân quyền
│   ├── models/         # Sequelize models
│   ├── routes/         # REST API
│   ├── scripts/        # Script seed và tiện ích dữ liệu
│   └── server.js
├── frontend/src/
│   ├── api/            # Gọi API
│   ├── components/
│   ├── context/        # Auth context
│   └── pages/          # Trang cho bệnh nhân, bác sĩ, admin
└── db.sql              # Schema và dữ liệu mẫu
```
