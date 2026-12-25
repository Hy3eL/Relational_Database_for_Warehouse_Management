USE warehouse_db;

-- Q1: All registered maintenance teams
SELECT team_code, team_name
FROM team
ORDER BY team_name;

-- Q4: Current available stock of each material
SELECT material_code, material_name, available_stock
FROM material_stock
ORDER BY material_code;

-- Q5: Materials issued to one team on one day
SELECT i.issue_number, m.material_name, l.quantity, m.unit
FROM issue i
JOIN issue_line l ON l.issue_number = i.issue_number
JOIN material m ON m.material_code = l.material_code
WHERE i.team_code = 'MECH' AND i.issue_date = '2026-12-14';

-- Q6: Equipment not yet returned and the team holding it
SELECT t.team_name, m.material_name, i.issue_date,
       l.quantity - COALESCE(SUM(r.quantity), 0) AS outstanding
FROM issue_line l
JOIN issue i ON i.issue_number = l.issue_number
JOIN team t ON t.team_code = i.team_code
JOIN material m ON m.material_code = l.material_code
JOIN category c ON c.category_identifier = m.category_identifier
LEFT JOIN material_return r ON r.issue_line_identifier = l.issue_line_identifier
WHERE c.is_returnable = TRUE
GROUP BY l.issue_line_identifier, t.team_name, m.material_name, i.issue_date, l.quantity
HAVING outstanding > 0
ORDER BY i.issue_date;

-- Q8: Materials at or below their minimum stock level
SELECT material_code, material_name, available_stock, minimum_stock
FROM material_stock
WHERE available_stock <= minimum_stock;

-- Q9: Full transaction history of one material (C01, M8 screws)
SELECT receipt_date AS transaction_date, 'Receipt' AS transaction_type, quantity
FROM receipt
WHERE material_code = 'C01'
UNION ALL
SELECT i.issue_date, 'Issue', l.quantity
FROM issue_line l
JOIN issue i ON i.issue_number = l.issue_number
WHERE l.material_code = 'C01'
UNION ALL
SELECT r.return_date, 'Return', r.quantity
FROM material_return r
JOIN issue_line l ON l.issue_line_identifier = r.issue_line_identifier
WHERE l.material_code = 'C01'
ORDER BY transaction_date;