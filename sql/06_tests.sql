USE warehouse_db;
-- Run ONE test at a time. ROLLBACK undoes the change, so the test data stays the same.

-- Test 1: successful issue (screwdriver set: 14 -> 12)
START TRANSACTION;
INSERT INTO issue_line (issue_number, material_code, quantity) VALUES (1, 'T02', 2);
SELECT material_name, available_stock FROM material_stock WHERE material_code = 'T02';
ROLLBACK;

-- Test 2: issue more than available (must fail)
INSERT INTO issue_line (issue_number, material_code, quantity) VALUES (1, 'T02', 999);

-- Test 3: full return (angle grinder: 3 -> 5)
START TRANSACTION;
INSERT INTO material_return (issue_line_identifier, return_date, quantity) VALUES (11, '2026-12-20', 2);
SELECT material_name, available_stock FROM material_stock WHERE material_code = 'P02';
ROLLBACK;

-- Test 4: partial return (angle grinder: 3 -> 4)
START TRANSACTION;
INSERT INTO material_return (issue_line_identifier, return_date, quantity) VALUES (11, '2026-12-20', 1);
SELECT material_name, available_stock FROM material_stock WHERE material_code = 'P02';
ROLLBACK;

-- Test 5: return more than issued (must fail)
INSERT INTO material_return (issue_line_identifier, return_date, quantity) VALUES (11, '2026-12-20', 5);

-- Test 6: negative quantity (must fail)
INSERT INTO issue_line (issue_number, material_code, quantity) VALUES (1, 'T02', -5);

-- Test 7: issue to a team that does not exist (must fail)
INSERT INTO issue (team_code, issue_date) VALUES ('XXXX', '2026-12-22');

-- Test 8: stock updates after a receipt (cutting discs: 15 -> 45)
START TRANSACTION;
INSERT INTO receipt (material_code, receipt_date, quantity) VALUES ('C06', '2026-12-22', 30);
SELECT material_name, available_stock FROM material_stock WHERE material_code = 'C06';
ROLLBACK;

-- Extra: updating stored data (grease minimum stock: 8 -> 10)
START TRANSACTION;
UPDATE material SET minimum_stock = 10 WHERE material_code = 'C04';
SELECT material_name, minimum_stock FROM material WHERE material_code = 'C04';
ROLLBACK;