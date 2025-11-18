-- File: shop_clothes_schema.sql
-- MySQL (InnoDB); charset utf8mb4
SET FOREIGN_KEY_CHECKS = 0;

DROP DATABASE IF EXISTS shop_clothes;
CREATE DATABASE shop_clothes CHARACTER SET = 'utf8mb4' COLLATE = 'utf8mb4_unicode_ci';
USE shop_clothes;

-- ================================
-- BẢNG: TAIKHOAN (tài khoản hệ thống: user/admin/staff)
-- ================================
DROP TABLE IF EXISTS taikhoan;
CREATE TABLE taikhoan (
  idtk INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL, -- lưu hash (bcrypt/argon2)
  role ENUM('user','admin','staff') NOT NULL DEFAULT 'user',
  email VARCHAR(100) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  status TINYINT NOT NULL DEFAULT 1 -- 1: hoạt động, 0: khoá
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: KHACHHANG
-- ================================
DROP TABLE IF EXISTS khachhang;
CREATE TABLE khachhang (
  idkh INT AUTO_INCREMENT PRIMARY KEY,
  idtk INT NULL,
  tenkh VARCHAR(150) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  ngaysinh DATE NULL,
  phone VARCHAR(20) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_khachhang_taikhoan FOREIGN KEY (idtk) REFERENCES taikhoan(idtk) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: DIACHI (một khách có thể có nhiều địa chỉ)
-- ================================
DROP TABLE IF EXISTS diachi;
CREATE TABLE diachi (
  iddc INT AUTO_INCREMENT PRIMARY KEY,
  idkh INT NOT NULL,
  diachi_text VARCHAR(255) NOT NULL,
  thanhpho VARCHAR(100) NULL,
  quan_huyen VARCHAR(100) NULL,
  macdinh TINYINT NOT NULL DEFAULT 0, -- 1: địa chỉ mặc định
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_diachi_khachhang FOREIGN KEY (idkh) REFERENCES khachhang(idkh) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: DANHMUC
-- ================================
DROP TABLE IF EXISTS danhmuc;
CREATE TABLE danhmuc (
  iddm INT AUTO_INCREMENT PRIMARY KEY,
  tendm VARCHAR(100) NOT NULL,
  mota TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: THUONGHIEU (brand)
-- ================================
DROP TABLE IF EXISTS thuonghieu;
CREATE TABLE thuonghieu (
  idth INT AUTO_INCREMENT PRIMARY KEY,
  tenth VARCHAR(100) NOT NULL,
  mota TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: SANPHAM
-- ================================
DROP TABLE IF EXISTS sanpham;
CREATE TABLE sanpham (
  idsp INT AUTO_INCREMENT PRIMARY KEY,
  iddm INT NULL,
  idth INT NULL,
  tensp VARCHAR(200) NOT NULL,
  gia DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  mota TEXT NULL,
  soluong_ton INT NOT NULL DEFAULT 0,
  trangthai ENUM('con_hang','het_hang') NOT NULL DEFAULT 'con_hang',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_sanpham_danhmuc FOREIGN KEY (iddm) REFERENCES danhmuc(iddm) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_sanpham_thuonghieu FOREIGN KEY (idth) REFERENCES thuonghieu(idth) ON DELETE SET NULL ON UPDATE CASCADE,
  INDEX idx_sanpham_tendm (tensp(100))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: ANH_SANPHAM (nhiều ảnh cho 1 sản phẩm)
-- ================================
DROP TABLE IF EXISTS anh_sanpham;
CREATE TABLE anh_sanpham (
  id INT AUTO_INCREMENT PRIMARY KEY,
  idsp INT NOT NULL,
  url VARCHAR(255) NOT NULL,
  is_main TINYINT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_anhsp_sanpham FOREIGN KEY (idsp) REFERENCES sanpham(idsp) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: GIOHANG (lưu tạm giỏ hàng)
-- ================================
DROP TABLE IF EXISTS giohang;
CREATE TABLE giohang (
  idgh INT AUTO_INCREMENT PRIMARY KEY,
  idkh INT NOT NULL,
  idsp INT NOT NULL,
  soluong INT NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_giohang_khachhang FOREIGN KEY (idkh) REFERENCES khachhang(idkh) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_giohang_sanpham FOREIGN KEY (idsp) REFERENCES sanpham(idsp) ON DELETE CASCADE ON UPDATE CASCADE,
  UNIQUE KEY uk_giohang_kh_sp (idkh, idsp)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: VOUCHER (mã giảm giá)
-- ================================
DROP TABLE IF EXISTS voucher;
CREATE TABLE voucher (
  idvc INT AUTO_INCREMENT PRIMARY KEY,
  magiamgia VARCHAR(50) NOT NULL UNIQUE,
  giatri_tien DECIMAL(12,2) DEFAULT 0.00,
  giatri_phantram DECIMAL(5,2) DEFAULT 0.00,
  soluong INT DEFAULT 0, -- số lượng mã
  het_han DATE,
  active TINYINT NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: DONHANG (đơn hàng)
-- ================================
DROP TABLE IF EXISTS donhang;
CREATE TABLE donhang (
  iddh INT AUTO_INCREMENT PRIMARY KEY,
  idkh INT NOT NULL,
  iddc INT NULL, -- địa chỉ giao (tham chiếu đến DIACHI)
  idvc INT NULL, -- voucher áp dụng (nếu có)
  ngaydat DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  tongtien DECIMAL(14,2) NOT NULL DEFAULT 0.00, -- trước giảm
  giamgia DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  thanhtien DECIMAL(14,2) NOT NULL DEFAULT 0.00, -- sau giảm
  trangthai_don ENUM('cho_xac_nhan','dang_xu_ly','dang_giao','da_giao','hoan_thanh','huy') NOT NULL DEFAULT 'cho_xac_nhan',
  trangthai_thanhtoan ENUM('chua_thanh_toan','dang_thanh_toan','da_thanh_toan','that_bai') NOT NULL DEFAULT 'chua_thanh_toan',
  ghichu TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_donhang_khachhang FOREIGN KEY (idkh) REFERENCES khachhang(idkh) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_donhang_diachi FOREIGN KEY (iddc) REFERENCES diachi(iddc) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_donhang_voucher FOREIGN KEY (idvc) REFERENCES voucher(idvc) ON DELETE SET NULL ON UPDATE CASCADE,
  INDEX idx_donhang_ngaydat (ngaydat)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: CHITIET_DONHANG
-- ================================
DROP TABLE IF EXISTS chitiet_donhang;
CREATE TABLE chitiet_donhang (
  idct INT AUTO_INCREMENT PRIMARY KEY,
  iddh INT NOT NULL,
  idsp INT NOT NULL,
  tensp VARCHAR(255) NOT NULL,
  dongia DECIMAL(12,2) NOT NULL,
  soluong INT NOT NULL DEFAULT 1,
  thanhtien DECIMAL(14,2) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_ctdh_donhang FOREIGN KEY (iddh) REFERENCES donhang(iddh) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_ctdh_sanpham FOREIGN KEY (idsp) REFERENCES sanpham(idsp) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: THANHTOAN (thông tin thanh toán / giao dịch)
-- ================================
DROP TABLE IF EXISTS thanhtoan;
CREATE TABLE thanhtoan (
  idtt INT AUTO_INCREMENT PRIMARY KEY,
  iddh INT NOT NULL,
  hinhthuc ENUM('COD','momo','bank','zalopay','paypal','stripe') NOT NULL,
  trangthai ENUM('chua','thanh_cong','that_bai','huy') NOT NULL DEFAULT 'chua',
  magiaodich VARCHAR(150) NULL,
  thongtin TEXT NULL, -- json thô lưu response
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_thanhtoan_donhang FOREIGN KEY (iddh) REFERENCES donhang(iddh) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: OTP_RESET (quên mật khẩu)
-- ================================
DROP TABLE IF EXISTS otp_reset;
CREATE TABLE otp_reset (
  id INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(100) NOT NULL,
  otp VARCHAR(10) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expired_at DATETIME NOT NULL,
  used TINYINT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================
-- BẢNG: STOCK_LOG (nhật ký tồn kho)
-- ================================
DROP TABLE IF EXISTS stock_log;
CREATE TABLE stock_log (
  id INT AUTO_INCREMENT PRIMARY KEY,
  idsp INT NOT NULL,
  thaydoi INT NOT NULL, -- +x nhập kho, -x bán
  lydo VARCHAR(255) NULL,
  nguoi_thuc_hien VARCHAR(100) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_stocklog_sanpham FOREIGN KEY (idsp) REFERENCES sanpham(idsp) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ================================
-- MỘT SỐ INDEX HỖ TRỢ TRUY VẤN
-- ================================
CREATE INDEX idx_sanpham_dm_th ON sanpham (iddm, idth);
CREATE INDEX idx_khachhang_email ON khachhang (email);
CREATE INDEX idx_taikhoan_username ON taikhoan (username);

SET FOREIGN_KEY_CHECKS = 1;
