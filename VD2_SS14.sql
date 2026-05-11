USE RikkeiClinicDB_SS14;

DELIMITER //

CREATE PROCEDURE TransferBed(IN p_patient_id INT, IN p_new_bed_id INT)
BEGIN
	-- Thao tác 1: Giải phóng giường cũ
	UPDATE Beds SET patient_id = NULL WHERE patient_id = p_patient_id;

	-- Thao tác 2: Gán giường mới
	UPDATE Beds SET patient_id = p_patient_id WHERE bed_id = p_new_bed_id;
END //

DELIMITER ;

-- Phàn A : Phân tích 
-- giải thích 
/* Bệnh nhân có thể bị mất giường tạm thời khi đang chuyển
giường đã vi phạm tính chất Atomicity trong ACID 
Vì phải đồng thời xảy ra 2 thao tác được thực hiện 1 khối duy nhất :
nên sẽ thành công hết hoặc thất bại hết
*/

-- Phần B : Sửa chữa mã nguồn 
-- Viết lệnh DROP để xóa thủ tục TransferBed cũ.
DROP PROCEDURE IF EXISTS TransferBed;

-- Viết lệnh CREATE tạo lại thủ tục TransferBed mới.
--  Cấu trúc mã phải bổ sung các lệnh START TRANSACTION, COMMIT và cơ chế bắt lỗi 
-- kết hợp ROLLBACK để đảm bảo: Nếu quá trình thực thi bị lỗi, 
-- toàn bộ thay đổi phải được hoàn nguyên về trạng thái ban đầu.

DELIMITER //

CREATE PROCEDURE TransferBed(
    IN p_patient_id INT,
    IN p_new_bed_id INT
)

BEGIN

    START TRANSACTION;

    UPDATE Beds
    SET patient_id = NULL
    WHERE patient_id = p_patient_id;

    UPDATE Beds
    SET patient_id = p_patient_id
    WHERE bed_id = p_new_bed_id;

    COMMIT;

END //

DELIMITER ;

CALL TransferBed(1, 5);