CREATE TABLE IF NOT EXISTS phonebook_db.phonebook (id INT NOT NULL AUTO_INCREMENT, name VARCHAR(100) NOT NULL, number VARCHAR(100) NOT NULL, PRIMARY KEY (id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO phonebook_db.phonebook (name, number) SELECT 'Callahan', '1234567890' WHERE NOT EXISTS (SELECT 1 FROM phonebook_db.phonebook WHERE name='Callahan');
INSERT INTO phonebook_db.phonebook (name, number) SELECT 'Sergio Taco', '67854' WHERE NOT EXISTS (SELECT 1 FROM phonebook_db.phonebook WHERE name='Sergio Taco');
INSERT INTO phonebook_db.phonebook (name, number) SELECT 'Vincenzo Altobelli', '876543554' WHERE NOT EXISTS (SELECT 1 FROM phonebook_db.phonebook WHERE name='Vincenzo Altobelli');
