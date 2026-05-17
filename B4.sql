-- Trigger chống trùng lịch khi INSERT
DROP TRIGGER IF EXISTS PreventDoubleBookingInsert;

DELIMITER //
CREATE TRIGGER PreventDoubleBookingInsert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_date = NEW.appointment_date
          AND status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END;
//
DELIMITER ;

-- Trigger chống trùng lịch khi UPDATE
DROP TRIGGER IF EXISTS PreventDoubleBookingUpdate;

DELIMITER //
CREATE TRIGGER PreventDoubleBookingUpdate
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_date = NEW.appointment_date
          AND status <> 'Cancelled'
          AND appointment_id <> NEW.appointment_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END;
//
DELIMITER ;
-- 1. Lịch mới đưa vào khung giờ hoàn toàn trống → Thành công
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status)
VALUES (200, 1, 101, '2026-07-01 08:00:00', 'Pending');

-- 2. Lịch mới đưa vào khung giờ đang có ca 'Pending' → Bị chặn & Báo lỗi
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status)
VALUES (201, 2, 101, '2026-06-10 08:30:00', 'Pending');

-- 3. Lịch mới đưa vào khung giờ đang có ca 'Cancelled' → Thành công
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status)
VALUES (202, 3, 101, '2026-05-02 10:00:00', 'Pending');

-- 4. Cập nhật trạng thái một ca khám từ 'Pending' sang 'Completed' → Thành công
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;
