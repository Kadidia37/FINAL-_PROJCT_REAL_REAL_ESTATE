-- =========================================================
-- Real Estate Agency Portal Starter SQL
-- Spring 2026
-- =========================================================

CREATE DATABASE IF NOT EXISTS real_estate_portal_db;
USE real_estate_portal_db;
DROP TABLE IF EXISTS Favorites;
DROP TABLE IF EXISTS Transactions;
DROP TABLE IF EXISTS Inquiries;
DROP TABLE IF EXISTS Properties;
DROP TABLE IF EXISTS Users;

CREATE TABLE Users (
    userId INT NOT NULL AUTO_INCREMENT,
    userName VARCHAR(50) NOT NULL UNIQUE,
    contactInfo VARCHAR(200),
    passwordHash VARCHAR(255) NOT NULL,
    userType ENUM('agent', 'buyer', 'renter') NOT NULL,
    PRIMARY KEY (userId)
);



CREATE TABLE Properties (
propertyId INT NOT NULL UNIQUE AUTO_INCREMENT,
title VARCHAR(100) NOT NULL,
propertyType VARCHAR(50) NOT NULL,
address VARCHAR(200) NOT NULL,
city VARCHAR(100) NOT NULL,
price DECIMAL(12,2) NOT NULL,
status ENUM('available', 'sold', 'rented') NOT NULL DEFAULT 'available',
agentId INT NOT NULL,
PRIMARY KEY (propertyId),
FOREIGN KEY (agentId) references Users(userId)
);

CREATE TABLE Inquiries (
inquiryId INT NOT NULL UNIQUE AUTO_INCREMENT,
userId INT NOT NULL,
propertyId INT NOT NULL,
message VARCHAR(255) NOT NULL,
inquiryDate DATETIME NOT NULL,
PRIMARY KEY (inquiryId),
FOREIGN KEY (userId) REFERENCES Users(userId),
FOREIGN KEY (propertyId) REFERENCES Properties(propertyId)
);




CREATE TABLE Transactions (

transactionId INT NOT NULL UNIQUE AUTO_INCREMENT,
propertyId INT NOT NULL,
userId INT NOT NULL,
transactionType ENUM('sale', 'rental') NOT NULL,
transactionDate DATETIME NOT NULL,
amount DECIMAL(12,2) NOT NULL,
PRIMARY KEY (transactionId),
FOREIGN KEY (propertyId) REFERENCES Properties(propertyId),
FOREIGN KEY (userId)REFERENCES Users(userId)
);



CREATE TABLE Favorites (
favoriteId INT NOT NULL UNIQUE AUTO_INCREMENT,
userId INT NOT NULL,
propertyId INT NOT NULL,
savedDate DATETIME NOT NULL,
PRIMARY KEY(favoriteId),
FOREIGN KEY (userId) REFERENCES Users(userId),
FOREIGN KEY (propertyId) REFERENCES Properties(propertyId)
);


-- ---------------------------------------------------------
-- Sample Data
-- NOTE: Password hashes below are placeholders.
-- ---------------------------------------------------------
INSERT INTO Users (userName, contactInfo, passwordHash, userType) VALUES
('agent_maria', 'maria@agency.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'agent'),
('buyer_james', 'james@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'buyer'),
('renter_lisa', 'lisa@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'renter');


INSERT INTO Properties (title, propertyType, address, city, price, status, agentId) VALUES
('Harlem luxury Condo', 'Studio', '435 west 119 street', 'New York', 350000.00, 'available', 1),
('Kadidia luxury house', 'Apartment', '456 Oak Ave', 'Brooklyn', 2000000.00, 'available', 1),
('Yanilda Mansion', 'House', '789 Pine Rd', 'New Haven', 5000000.00, 'available', 1);

INSERT INTO Inquiries (userId, propertyId, message, inquiryDate) VALUES
(2, 1, 'Is this property still available for viewing?', NOW()),
(3, 3, 'Can I schedule a tour for the studio loft?', NOW()),
(2, 2, 'What are the HOA fees for Kadidia luxury house?', NOW());

INSERT INTO Transactions (propertyId, userId, transactionType, transactionDate, amount) VALUES
(1, 2, 'sale', NOW(), 350000.00),
(3, 3, 'rental', NOW(), 1800.00),
(2, 2, 'sale', NOW(), 2000000.00);

INSERT INTO Favorites (userId, propertyId, savedDate) VALUES
(2, 1, NOW()),
(3, 3, NOW()), 
(2, 2, NOW());

DELIMITER $$
CREATE PROCEDURE AddOrUpdateUser(
    IN p_userId INT,
    IN p_userName VARCHAR(50),
    IN p_contactInfo VARCHAR(200),
    IN p_passwordHash VARCHAR(255),
    IN p_userType ENUM('agent', 'buyer', 'renter')
)


BEGIN
    IF p_userId IS NULL OR p_userId = 0 THEN
        INSERT INTO Users (userName, contactInfo, passwordHash, userType)
        VALUES (p_userName, p_contactInfo, p_passwordHash, p_userType);
    ELSE
        UPDATE Users
        SET userName = p_userName,
            contactInfo = p_contactInfo,
            passwordHash = p_passwordHash,
            userType = p_userType
        WHERE userId = p_userId;
    END IF;
END$$
DELIMITER ;


DELIMITER $$
CREATE PROCEDURE ProcessTransaction(
    IN p_propertyId INT,
    IN p_userId INT,
    IN p_transactionType ENUM('sale', 'rental'),
    IN p_amount DECIMAL(12,2)
)
BEGIN
    INSERT INTO Transactions (propertyId, userId, transactionType, transactionDate, amount)
    VALUES (p_propertyId, p_userId, p_transactionType, NOW(), p_amount);

    IF p_transactionType = 'sale' THEN
        UPDATE Properties SET status = 'sold' WHERE propertyId = p_propertyId;
    ELSEIF p_transactionType = 'rental' THEN
        UPDATE Properties SET status = 'rented' WHERE propertyId = p_propertyId;
    END IF;
END$$
DELIMITER ;


CREATE OR REPLACE VIEW PropertyListingView AS
SELECT
    p.propertyId,
    p.title,
    p.propertyType,
    p.city,
    p.price,
    p.status,
    u.userName AS agentName
FROM Properties p
JOIN Users u ON p.agentId = u.userId;


DELIMITER $$
CREATE TRIGGER AfterTransactionInsert
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN
    IF NEW.transactionType = 'sale' THEN
        UPDATE Properties SET status = 'sold' WHERE propertyId = NEW.propertyId;
    ELSEIF NEW.transactionType = 'rental' THEN
        UPDATE Properties SET status = 'rented' WHERE propertyId = NEW.propertyId;
    END IF;
END$$
DELIMITER ;






