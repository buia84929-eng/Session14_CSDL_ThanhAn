USE RikkeiClinicDB_SS14;

DELIMITER //

CREATE PROCEDURE PayHospitalFee(IN p_patient_id INT, IN p_amount DECIMAL(18,2))
BEGIN
-- Bước 1: Trừ tiền trong ví
UPDATE Wallets SET balance = balance - p_amount WHERE patient_id = p_patient_id;

-- Giả lập sự cổ hệ thông bát ngờ xảy ra tại đây (Cúp điện, rớt mạng ... )
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loi: He thong gap su co mang đot ngot!';

-- Bước 2: Giảm trừ công nợ (Lệnh này không kịp chạy)
UPDATE Patient_Invoices SET total_due = total_due - p_amount WHERE patient_id = p_patient_id;
END //

DELIMITER ;

-- Phần A : Phân tích 

-- Viết lệnh CALL để tái hiện lỗi, sau đó viết lệnh SELECT 
-- kiểm tra bảng Wallets và Patient_Invoices.

CALL PayHospitalFee(1, 500000);

SELECT * 
FROM Wallets
WHERE patient_id = 1;

SELECT * 
FROM Patient_Invoices
WHERE patient_id = 1;

-- Giải thích ngắn gọn (2–3 dòng)
/*  Transaction phải đảm bảo hoặc tất cả lệnh thành công hoặc tất cả bị hủy
 nhưng ở đây tiền đã bị trừ nhưng công nợ chưa giảm nên dữ liệu 
 không được đồng bộ
*/

-- Phần B : Sửa chữa mã nguồn 
-- Xóa (DROP) thủ tục cũ và viết lại thủ tục PayHospitalFee mới.
DROP PROCEDURE IF EXISTS PayHospitalFee;

-- Bổ sung các lệnh START TRANSACTION, COMMIT và ROLLBACK để đảm bảo nếu 
-- gặp sự cố, thao tác trừ tiền sẽ bị hoàn tác.

DELIMITER //

CREATE PROCEDURE PayHospitalFee(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2)
)

BEGIN

    START TRANSACTION;

    UPDATE Wallets
    SET balance = balance - p_amount
    WHERE patient_id = p_patient_id;

    UPDATE Patient_Invoices
    SET total_due = total_due - p_amount
    WHERE patient_id = p_patient_id;

    COMMIT;

END //

DELIMITER ;

CALL PayHospitalFee(1, 500000);