-- 1. Hướng tiếp cận 1 – Lọc trễ (Bad Practice)
-- Luồng xử lý:
-- Đọc toàn bộ bảng bookings
-- GROUP BY theo hotel_id
-- Trong HAVING:
-- Đếm số đơn COMPLETED
-- Tính AVG chỉ trên đơn COMPLETED
-- Loại bỏ các nhóm không đạt


-- hướng 2
-- Luồng xử lý:
-- WHERE lọc ngay các đơn COMPLETED
-- Dataset giảm mạnh
-- GROUP BY hotel_id
-- HAVING:
-- COUNT >= 50
-- AVG > 3 triệu

/*
So sánh hiệu năng (Trade-off)
Giả định dữ liệu:
Tổng: 10 triệu đơn
COMPLETED: 2 triệu
FAIL/CANCEL: 8 triệu
Cách 1 – Lọc trễ
CPU:
Phải chạy CASE WHEN trên 10 triệu dòng
Tính:
SUM có điều kiện
AVG có điều kiện
Tốn nhiều phép tính không cần thiết
RAM:
GROUP BY phải giữ:
nhiều record trung gian hơn
Hash aggregate / sort aggregate tốn bộ nhớ
I/O:
Đọc toàn bộ bảng
Không tận dụng được index tốt (vì không lọc sớm)
Tổng kết:

Xử lý dữ liệu “rác” trước → tốn tài nguyên → rồi mới bỏ

Cách 2 – Lọc sớm
CPU:
Chỉ xử lý ~2 triệu dòng
Không cần CASE WHEN
Tính toán đơn giản hơn
RAM:
GROUP BY trên dataset nhỏ → ít memory hơn
I/O:
Có thể tận dụng index (ví dụ index trên status)
Giảm lượng dữ liệu phải đọc
Tổng kết:

Loại bỏ dữ liệu thừa từ đầu → mọi bước sau đều nhẹ hơn
*/

SELECT hotel_id
FROM bookings
WHERE status = 'COMPLETED'
GROUP BY hotel_id
HAVING 
    COUNT(*) >= 50
    AND AVG(total_price) > 3000000;