USE warehouse_db;

DROP VIEW IF EXISTS material_stock;
DROP TRIGGER IF EXISTS check_issue_stock;
DROP TRIGGER IF EXISTS check_return;
DROP TRIGGER IF EXISTS no_issue_update;
DROP TRIGGER IF EXISTS no_line_update;
DROP TRIGGER IF EXISTS no_line_delete;
DROP TRIGGER IF EXISTS no_return_update;
DROP TRIGGER IF EXISTS no_return_delete;
DROP TRIGGER IF EXISTS no_receipt_update;
DROP TRIGGER IF EXISTS no_receipt_delete;

CREATE VIEW material_stock AS
SELECT m.material_code, m.material_name, m.minimum_stock,
    m.initial_stock
    + COALESCE((SELECT SUM(r.quantity) FROM receipt r WHERE r.material_code = m.material_code), 0)
    - COALESCE((SELECT SUM(l.quantity) FROM issue_line l WHERE l.material_code = m.material_code), 0)
    + COALESCE((SELECT SUM(mr.quantity) FROM material_return mr
                JOIN issue_line l ON l.issue_line_identifier = mr.issue_line_identifier
                WHERE l.material_code = m.material_code), 0) AS available_stock
FROM material m;

CREATE TRIGGER check_issue_stock BEFORE INSERT ON issue_line
FOR EACH ROW
BEGIN
    IF NEW.quantity > (SELECT available_stock FROM material_stock
                       WHERE material_code = NEW.material_code) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough stock';
    END IF;
END//

CREATE TRIGGER check_return BEFORE INSERT ON material_return
FOR EACH ROW
BEGIN
    IF NEW.quantity + (SELECT COALESCE(SUM(quantity), 0) FROM material_return
                       WHERE issue_line_identifier = NEW.issue_line_identifier)
       > (SELECT quantity FROM issue_line
          WHERE issue_line_identifier = NEW.issue_line_identifier) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return exceeds issued quantity';
    END IF;

    IF NEW.return_date < (SELECT i.issue_date FROM issue i
                          JOIN issue_line l ON l.issue_number = i.issue_number
                          WHERE l.issue_line_identifier = NEW.issue_line_identifier) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return date is before issue date';
    END IF;
END//

CREATE TRIGGER no_issue_update BEFORE UPDATE ON issue FOR EACH ROW
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'History cannot be changed';
CREATE TRIGGER no_line_update BEFORE UPDATE ON issue_line FOR EACH ROW
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'History cannot be changed';
CREATE TRIGGER no_line_delete BEFORE DELETE ON issue_line FOR EACH ROW
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'History cannot be deleted';
CREATE TRIGGER no_return_update BEFORE UPDATE ON material_return FOR EACH ROW
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'History cannot be changed';
CREATE TRIGGER no_return_delete BEFORE DELETE ON material_return FOR EACH ROW
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'History cannot be deleted';
CREATE TRIGGER no_receipt_update BEFORE UPDATE ON receipt FOR EACH ROW
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'History cannot be changed';
CREATE TRIGGER no_receipt_delete BEFORE DELETE ON receipt FOR EACH ROW
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'History cannot be deleted';

SHOW TRIGGERS;