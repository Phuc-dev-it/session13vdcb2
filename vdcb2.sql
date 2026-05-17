USE RikkeiClinicDB;

-- =============================================
-- PHẦN A: PHÂN TÍCH LỖI
-- =============================================

DELIMITER //
CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF NEW.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không được phép thao tác trên lịch khám này';
    END IF;
END //
DELIMITER ;

-- Tái hiện lỗi: cập nhật hợp lệ nhưng bị chặn sai
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- Giải thích: OLD chứa trạng thái đang có trong DB, NEW chứa giá trị muốn ghi vào.
-- Trigger dùng NEW.status nên chặn cả những lần chuyển sang Completed hợp lệ → sai.

-- =============================================
-- PHẦN B: SỬA CHỮA MÃ NGUỒN
-- =============================================

DROP TRIGGER IF EXISTS PreventStatusRevert;

DELIMITER //
CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không được phép thao tác trên lịch khám đã hoàn thành';
    END IF;
END //
DELIMITER ;

-- =============================================
-- PHẦN C: KIỂM TRA
-- =============================================

-- Test 1: Pending → Completed → THÀNH CÔNG
UPDATE Appointments SET status = 'Completed' WHERE appointment_id = 104;

-- Test 2: Completed → Pending → BỊ CHẶN
UPDATE Appointments SET status = 'Pending' WHERE appointment_id = 105;

-- Test 3: Completed → Cancelled → BỊ CHẶN
UPDATE Appointments SET status = 'Cancelled' WHERE appointment_id = 104;

-- Xem kết quả
SELECT appointment_id, patient_id, doctor_id, appointment_date, status
FROM Appointments;