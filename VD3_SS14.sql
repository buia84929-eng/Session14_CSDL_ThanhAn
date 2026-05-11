USE RikkeiClinicDB_SS14;

-- Xác định dữ liệu đầu vào và đầu ra. 
-- Đề xuất loại tham số phù hợp để vừa nhận dữ liệu, 
-- vừa trả về thông báo trạng thái? 
/*  - Đầu vào: p_patient_id → mã bệnh nhân
			   p_medicine_id → mã thuốc
			   p_quantity → số lượng cấp phát
- Đầu ra: message => thông báo trạng thái
Loại tham số phù hợp: IN => nhận dữ liệu đầu vào
					  OUT => trả thông báo trạng thái
*/

-- Đưa ra giải pháp (áp dụng kiểm soát giao dịch) và các bước thực hiện. 
/*  Dùng transaction : 
- Nếu đủ tồn kho : trừ trong kho, cộng công nợ, commit
- Nếu không đủ kho : rollback , trả thông báo lỗi 
*/

-- Triển khai mã nguồn theo các bước thực hiện.
/*  Lấy tồn kho và giá thuốc : 
- Kiểm tra số lượng tồn
- Nếu không đủ: rollback, trả lỗi
- Nếu đủ: cập nhật kho, cập nhật công nợ, commit, trả thành công
*/

-- Kiểm thử: sử dụng 2 câu lệnh gọi truyền dữ liệu để thực hiện kiểm thử 
-- cho trường hợp Cấp phát hợp lệ và chặn + thông báo 
-- lỗi đúng khi dữ liệu số lượng vượt quá tồn kho.

DROP PROCEDURE IF EXISTS IssueMedicine;

DELIMITER //

CREATE PROCEDURE IssueMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT message VARCHAR(255)
)

BEGIN

    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);

    START TRANSACTION;

    SELECT stock, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    IF p_quantity > v_stock THEN
        ROLLBACK;
			SET message = 'Lỗi: Số lượng tồn kho không đủ';
    ELSE
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        UPDATE Patient_Invoices
        SET total_due = total_due + (p_quantity * v_price)
        WHERE patient_id = p_patient_id;
        COMMIT;

			SET message = 'Đã cấp phát thành công';

    END IF;

END //

DELIMITER ;
-- Hợp lệ 
CALL IssueMedicine(1, 1, 2, @message);

-- Không hợp lệ 
CALL IssueMedicine(1, 1, 100, @message);
