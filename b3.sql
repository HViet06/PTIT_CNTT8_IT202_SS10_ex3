USE rikkei_clinic_db;

/*
PHẦN A: PHÂN TÍCH & THIẾT KẾ

1. PHÂN TÍCH I/O

Các bảng đầu vào cần sử dụng:

- departments
  + department_id
  + department_name

- patients
  + patient_id
  + department_id

- invoices
  + patient_id
  + amount


2. GIẢI PHÁP TRIỂN KHAI

- Sử dụng LEFT JOIN để liên kết:
    departments -> patients
    patients -> invoices

- Sử dụng:
    COUNT(DISTINCT p.patient_id)
  để đếm tổng số bệnh nhân theo khoa

- Sử dụng:
    SUM(i.amount)
  để tính tổng doanh thu của từng khoa

- Sử dụng:
    GROUP BY
  để gom nhóm dữ liệu theo khoa.

- Đóng gói toàn bộ logic bằng VIEW:
    department_revenue_view


3. MỤC TIÊU BẢO MẬT

- Kế toán chỉ được xem dữ liệu tổng hợp
- Không được truy cập trực tiếp dữ liệu bệnh nhân
- View chứa:
    + COUNT()
    + SUM()
    + GROUP BY
  nên sẽ trở thành Non-updatable View

- Nếu cố UPDATE dữ liệu tổng hợp,
  hệ thống sẽ tự động báo lỗi và từ chối thao tác
*/


-- PHẦN B: TRIỂN KHAI VIEW

CREATE VIEW department_revenue_view AS
SELECT 
    d.department_id,
    d.department_name,
    COUNT(DISTINCT p.patient_id) AS total_patients,
    SUM(i.amount) AS total_revenue
FROM departments d
LEFT JOIN patients p
    ON d.department_id = p.department_id
LEFT JOIN invoices i
    ON p.patient_id = i.patient_id
GROUP BY 
    d.department_id,
    d.department_name;


-- KIỂM THỬ LUỒNG CHUẨN
SELECT *
FROM department_revenue_view;

-- Kết quả mong đợi:
--
-- department_id | department_name | total_patients | total_revenue
-- 1             | Khoa Noi        | 2              | 800000
-- 2             | Khoa Ngoai      | 1              | 1000000


-- =====================================================
-- KIỂM THỬ BẪY DỮ LIỆU
-- =====================================================

UPDATE department_revenue_view
SET total_revenue = 99999999
WHERE department_id = 1;

-- Kết quả:
-- SQL sẽ báo lỗi và từ chối UPDATE
--
-- Ví dụ lỗi:
-- ERROR 1288 (HY000):
-- The target table department_revenue_view
-- of the UPDATE is not updatable