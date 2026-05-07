USE RikkeiClinicDB;

DELIMITER //
CREATE PROCEDURE GetPatientDebt(
    IN p_Patient_ID INT,
    IN p_Phone VARCHAR(15),
    OUT p_TotalDebt DECIMAL(18,2),
    OUT p_Message VARCHAR(100)
)
BEGIN
    DECLARE v_Found_ID INT DEFAULT NULL;
    DECLARE v_Debt DECIMAL(18,2) DEFAULT 0;

    IF p_Patient_ID IS NULL AND p_Phone IS NULL THEN
        SET p_TotalDebt = 0;
        SET p_Message = 'Lỗi: Vui lòng nhập ít nhất Mã bệnh nhân (ID) hoặc Số điện thoại!';
    ELSE
        IF p_Patient_ID IS NOT NULL THEN
            SELECT p.patient_id, IFNULL(pi.total_due, 0) 
            INTO v_Found_ID, v_Debt
            FROM Patients p
            LEFT JOIN Patient_Invoices pi ON p.patient_id = pi.patient_id
            WHERE p.patient_id = p_Patient_ID;
            
        ELSEIF p_Phone IS NOT NULL THEN
            SELECT p.patient_id, IFNULL(pi.total_due, 0) 
            INTO v_Found_ID, v_Debt
            FROM Patients p
            LEFT JOIN Patient_Invoices pi ON p.patient_id = pi.patient_id
            WHERE p.phone = p_Phone;
        END IF;

        IF v_Found_ID IS NULL THEN
            SET p_TotalDebt = 0;
            SET p_Message = 'Lỗi: Không tìm thấy thông tin bệnh nhân trong hệ thống!';
        ELSE
            SET p_TotalDebt = v_Debt;
            SET p_Message = 'Tra cứu thành công!';
        END IF;
    END IF;
END //
DELIMITER ;

CALL GetPatientDebt(1, NULL, @Debt, @Msg);
SELECT 'Test 1 - Nhập ID' AS Kich_Ban, @Debt AS Tong_No, @Msg AS Trang_Thai;

CALL GetPatientDebt(NULL, '0912222333', @Debt, @Msg);
SELECT 'Test 2 - Nhập Phone' AS Kich_Ban, @Debt AS Tong_No, @Msg AS Trang_Thai;

CALL GetPatientDebt(NULL, NULL, @Debt, @Msg);
SELECT 'Test 3 - Để trống' AS Kich_Ban, @Debt AS Tong_No, @Msg AS Trang_Thai;

CALL GetPatientDebt(999, '0999999999', @Debt, @Msg);
SELECT 'Test 4 - Không tồn tại' AS Kich_Ban, @Debt AS Tong_No, @Msg AS Trang_Thai;