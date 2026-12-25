CREATE DATABASE IF NOT EXISTS warehouse_db;
USE warehouse_db;
CREATE TABLE team (
    team_code VARCHAR(10) PRIMARY KEY,
    team_name VARCHAR(50) NOT NULL
);
CREATE TABLE category (
    category_identifier INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    is_returnable BOOLEAN NOT NULL
);
CREATE TABLE material (
    material_code VARCHAR(10) PRIMARY KEY,
    category_identifier INT NOT NULL,
    material_name VARCHAR(100) NOT NULL,
    unit VARCHAR(20) NOT NULL,
    initial_stock INT NOT NULL CHECK (initial_stock >= 0),
    minimum_stock INT NOT NULL CHECK (minimum_stock >= 0),
    FOREIGN KEY (category_identifier) REFERENCES category(category_identifier)
);
CREATE TABLE issue (
    issue_number INT AUTO_INCREMENT PRIMARY KEY,
    team_code VARCHAR(10) NOT NULL,
    issue_date DATE NOT NULL,
    FOREIGN KEY (team_code) REFERENCES team(team_code),
    INDEX (issue_date)
);
CREATE TABLE issue_line (
    issue_line_identifier INT AUTO_INCREMENT PRIMARY KEY,
    issue_number INT NOT NULL,
    material_code VARCHAR(10) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    UNIQUE (issue_number, material_code),
    FOREIGN KEY (issue_number) REFERENCES issue(issue_number),
    FOREIGN KEY (material_code) REFERENCES material(material_code)
);
CREATE TABLE material_return (
    return_identifier INT AUTO_INCREMENT PRIMARY KEY,
    issue_line_identifier INT NOT NULL,
    return_date DATE NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    FOREIGN KEY (issue_line_identifier) REFERENCES issue_line(issue_line_identifier)
);
CREATE TABLE receipt (
    receipt_identifier INT AUTO_INCREMENT PRIMARY KEY,
    material_code VARCHAR(10) NOT NULL,
    receipt_date DATE NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    FOREIGN KEY (material_code) REFERENCES material(material_code),
    INDEX (receipt_date)
);

SHOW TABLES;