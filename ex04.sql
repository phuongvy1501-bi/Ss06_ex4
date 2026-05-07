/* 1. ĐỀ XUẤT ĐA GIẢI PHÁP (LUỒNG TƯ DUY):

   - Hướng tiếp cận 1 (Lọc Trễ - Bad Practice): 
     Dùng GROUP BY hotel_id trên toàn bộ bảng dữ liệu. Sau đó, tại mệnh đề HAVING, ta dùng 
     hàm SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) để đếm số đơn thành công.
     Cách này gom cả "rác" (đơn hủy, đơn lỗi) vào bộ nhớ để tính toán rồi mới lọc bỏ.

   - Hướng tiếp cận 2 (Lọc Sớm - Clean Code): 
     Dùng WHERE status = 'COMPLETED' để lọc ngay lập tức, chỉ giữ lại những dòng dữ liệu có ích.
     Sau đó mới GROUP BY và dùng HAVING để kiểm tra điều kiện số lượng đơn (COUNT) và doanh thu trung bình (AVG).

2. BẢNG SO SÁNH & ĐÁNH GIÁ (TRADE-OFF):

| Tiêu chí       | Cách 1 (Lọc trễ với HAVING)                | Cách 2 (Lọc sớm với WHERE)                |
|----------------|-------------------------------------------|-------------------------------------------|
| Hiệu năng      | Thấp (Rất chậm khi dữ liệu lớn)           | Cao (Tối ưu nhất)                         |
| Tải CPU        | Nặng: Phải tính toán trên cả đơn lỗi/hủy. | Nhẹ: Chỉ tính toán trên dữ liệu sạch.     |
| Tải RAM        | Nặng: Phải lưu trữ toàn bộ bản ghi vào bộ nhớ đệm để gom nhóm. | Nhẹ: Bộ nhớ chỉ chứa các bản ghi đã qua bộ lọc WHERE. |

   * Trả lời câu hỏi: Việc gom nhóm hàng triệu đơn thất bại ở Cách 1 rồi mới vứt đi bằng HAVING sẽ 
     khiến máy chủ Database phải tốn tài nguyên CPU để duyệt qua từng dòng và tốn RAM để duy trì 
     các nhóm (Groups) không cần thiết. Trong khi đó, Cách 2 giúp thu hẹp tập dữ liệu ngay từ đầu, 
     giảm số lần quét đĩa (I/O) và giúp các phép toán AVG/COUNT chạy nhanh hơn rất nhiều.

3. THỰC THI (SQL HOÀN CHỈNH & TỐI ƯU):
*/

SELECT 
    hotel_id,
    COUNT(booking_id) AS total_completed_bookings,
    AVG(total_price) AS average_revenue
FROM 
    Bookings
-- Lọc sớm: Chỉ lấy các đơn hàng thành công để xử lý
WHERE 
    status = 'COMPLETED'
GROUP BY 
    hotel_id
-- Kiểm tra điều kiện sau khi gom nhóm
HAVING 
    COUNT(booking_id) >= 50 
    AND AVG(total_price) > 3000000;