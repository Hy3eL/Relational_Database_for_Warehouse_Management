USE warehouse_db;
START TRANSACTION;

INSERT INTO team (team_code, team_name) VALUES
('MECH','Mechanical Maintenance'), ('ELEC','Electrical Maintenance'),
('AUTO','Automation'), ('WELD','Welding'), ('GEN','General Maintenance');

INSERT INTO category (category_identifier, category_name, is_returnable) VALUES
(1,'Hand Tools and Instruments',TRUE), (2,'Power Tools',TRUE), (3,'Consumables',FALSE);

INSERT INTO material (material_code, category_identifier, material_name, unit, initial_stock, minimum_stock) VALUES
('T01',1,'Wrench set','set',10,3),
('T02',1,'Screwdriver set','set',12,4),
('T03',1,'Digital multimeter','piece',6,2),
('T04',1,'Caliper','piece',5,2),
('T05',1,'Toolbox','piece',8,2),
('P01',2,'Cordless drill','piece',6,2),
('P02',2,'Angle grinder','piece',5,2),
('P03',2,'Welding machine','piece',3,1),
('P04',2,'Impact wrench','piece',4,1),
('C01',3,'M8 screws','piece',500,100),
('C02',3,'M10 bolts','piece',300,100),
('C03',3,'Lubricant oil','litre',40,10),
('C04',3,'Grease','kg',25,8),
('C05',3,'Welding electrodes','piece',200,80),
('C06',3,'Cutting discs','piece',50,20),
('C07',3,'Insulating tape','roll',60,15),
('C08',3,'Cable ties','piece',400,100),
('C09',3,'Fuses','piece',80,30),
('C10',3,'Ball bearings','piece',30,10),
('C11',3,'Sealing rings','piece',100,25),
('C12',3,'Work gloves','pair',45,20);

INSERT INTO receipt (material_code, receipt_date, quantity) VALUES
('C01','2026-12-01',200), ('C02','2026-12-01',100), ('C03','2026-12-03',10),
('C05','2026-12-05',50), ('C06','2026-12-08',10), ('C07','2026-12-10',20),
('C09','2026-12-12',20), ('T02','2026-12-15',2), ('P01','2026-12-18',1);

INSERT INTO issue (issue_number, team_code, issue_date) VALUES
(1,'MECH','2026-12-02'), (2,'ELEC','2026-12-04'), (3,'AUTO','2026-12-07'),
(4,'WELD','2026-12-09'), (5,'GEN','2026-12-11'), (6,'MECH','2026-12-14'),
(7,'MECH','2026-12-14'), (8,'WELD','2026-12-21');

INSERT INTO issue_line (issue_line_identifier, issue_number, material_code, quantity) VALUES
(1,1,'T01',2), (2,1,'C01',50),
(3,2,'T03',2), (4,2,'C07',5),
(5,3,'P01',1), (6,3,'C08',100),
(7,4,'P03',1), (8,4,'C05',150),
(9,5,'T05',2), (10,5,'C12',10),
(11,6,'P02',2), (12,6,'C06',45),
(13,7,'C03',5),
(14,8,'P03',1), (15,8,'C12',18);

INSERT INTO material_return (issue_line_identifier, return_date, quantity) VALUES
(1,'2026-12-02',2),
(3,'2026-12-05',1),
(5,'2026-12-10',1),
(7,'2026-12-09',1),
(9,'2026-12-16',1),
(2,'2026-12-03',10);

COMMIT;

SELECT 'team' AS table_name, COUNT(*) AS row_count FROM team
UNION ALL SELECT 'category', COUNT(*) FROM category
UNION ALL SELECT 'material', COUNT(*) FROM material
UNION ALL SELECT 'issue', COUNT(*) FROM issue
UNION ALL SELECT 'issue_line', COUNT(*) FROM issue_line
UNION ALL SELECT 'material_return', COUNT(*) FROM material_return
UNION ALL SELECT 'receipt', COUNT(*) FROM receipt;
