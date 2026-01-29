CREATE TABLE User1 (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15) CHECK (phone REGEXP '^[0-9]+$'),
    address VARCHAR(255)
);

CREATE TABLE Admin (
    admin_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    role VARCHAR(50) DEFAULT 'Municipal Officer'
);

CREATE TABLE Department (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE Complaint_Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE Location (
    location_id INT PRIMARY KEY AUTO_INCREMENT,
    ward_number INT NOT NULL,
    area_name VARCHAR(100) NOT NULL
);

CREATE TABLE Complaint_Status (
    status_id INT PRIMARY KEY AUTO_INCREMENT,
    status_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Complaint (
    complaint_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    category_id INT NOT NULL,
    department_id INT NOT NULL,
    location_id INT NOT NULL,
    status_id INT NOT NULL DEFAULT 1,
    description TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES User1(user_id),
    FOREIGN KEY (category_id) REFERENCES Complaint_Category(category_id),
    FOREIGN KEY (department_id) REFERENCES Department(department_id),
    FOREIGN KEY (location_id) REFERENCES Location(location_id),
    FOREIGN KEY (status_id) REFERENCES Complaint_Status(status_id)
);

CREATE TABLE Staff (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    department_id INT NOT NULL,
    phone VARCHAR(15),
    FOREIGN KEY (department_id) REFERENCES Department(department_id)
);

CREATE TABLE Contractor (
    contractor_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    service_type VARCHAR(100),
    phone VARCHAR(15)
);

CREATE TABLE Assignment (
    assignment_id INT PRIMARY KEY AUTO_INCREMENT,
    complaint_id INT NOT NULL,
    staff_id INT,
    contractor_id INT,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (complaint_id) REFERENCES Complaint(complaint_id),
    FOREIGN KEY (staff_id) REFERENCES Staff(staff_id),
    FOREIGN KEY (contractor_id) REFERENCES Contractor(contractor_id)
);

CREATE TABLE Feedback (
    feedback_id INT PRIMARY KEY AUTO_INCREMENT,
    complaint_id INT NOT NULL UNIQUE,
    user_id INT NOT NULL,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comments TEXT,
    FOREIGN KEY (complaint_id) REFERENCES Complaint(complaint_id),
    FOREIGN KEY (user_id) REFERENCES User1(user_id)
);

CREATE TABLE Complaint_Attachment (
    attachment_id INT PRIMARY KEY AUTO_INCREMENT,
    complaint_id INT NOT NULL,
    file_path VARCHAR(255) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (complaint_id) REFERENCES Complaint(complaint_id)
);



INSERT INTO User1 (name, email, phone, address) VALUES
('Ravi Kumar', 'ravi.kumar@gmail.com', '9876543210', 'Ward 12, Green Park'),
('Anita Sharma', 'anita.sharma@gmail.com', '9123456780', 'Ward 5, Model Town'),
('Mohammed Ali', 'mohammed.ali@gmail.com', '9988776655', 'Ward 8, Old City'),
('Priya Singh', 'priya.singh@gmail.com', '9112233445', 'Ward 2, Civil Lines'),
('John Mathew', 'john.mathew@gmail.com', '9001122334', 'Ward 10, Central Market');

INSERT INTO Admin (name, email, role) VALUES
('Suresh Gupta', 'suresh.gupta@municipality.gov', 'Chief Officer'),
('Meena Reddy', 'meena.reddy@municipality.gov', 'Complaint Manager');

INSERT INTO Department (department_name, description) VALUES
('Sanitation', 'Handles garbage collection and waste management'),
('Roads', 'Responsible for road maintenance and pothole repair'),
('Water Supply', 'Manages pipelines and water distribution'),
('Electricity', 'Handles streetlights and power issues');

INSERT INTO Complaint_Category (category_name, description) VALUES
('Garbage', 'Uncollected garbage or overflowing bins'),
('Pothole', 'Damaged roads or potholes'),
('Water Leakage', 'Broken pipelines or leakage'),
('Streetlight', 'Non-functional streetlights');

INSERT INTO Location (ward_number, area_name) VALUES
(12, 'Green Park'),
(5, 'Model Town'),
(8, 'Old City'),
(2, 'Civil Lines'),
(10, 'Central Market');

INSERT INTO Complaint_Status (status_name) VALUES
('Pending'),
('In Progress'),
('Resolved');

INSERT INTO Complaint (user_id, category_id, department_id, location_id, status_id, description) VALUES
(1, 1, 1, 1, 1, 'Garbage not collected for 3 days'),
(2, 2, 2, 2, 2, 'Large pothole near bus stop'),
(3, 3, 3, 3, 1, 'Water leakage in pipeline'),
(4, 4, 4, 4, 3, 'Streetlight not working in lane'),
(5, 2, 2, 5, 1, 'Multiple potholes in market road');

INSERT INTO Staff (name, department_id, phone) VALUES
('Rajesh Kumar', 1, '9876500011'),
('Sunil Mehta', 2, '9876500022'),
('Kavita Rao', 3, '9876500033'),
('Arun Nair', 4, '9876500044');

INSERT INTO Contractor (name, service_type, phone) VALUES
('CleanCity Pvt Ltd', 'Sanitation', '9876500055'),
('RoadFix Ltd', 'Road Maintenance', '9876500066'),
('HydroCare Services', 'Water Supply', '9876500077');

INSERT INTO Assignment (complaint_id, staff_id, contractor_id) VALUES
(1, 1, 1),
(2, 2, 2),
(3, 3, 3),
(4, 4, NULL),
(5, 2, 2);

INSERT INTO Feedback (complaint_id, user_id, rating, comments) VALUES
(1, 1, 4, 'Garbage cleared quickly'),
(2, 2, 3, 'Road repaired but took time'),
(4, 4, 5, 'Streetlight fixed immediately');

INSERT INTO Complaint_Attachment (complaint_id, file_path) VALUES
(1, '/uploads/garbage_photo.jpg'),
(2, '/uploads/pothole_photo.jpg'),
(3, '/uploads/water_leakage.jpg'),
(4, '/uploads/streetlight.jpg');

CREATE VIEW Complaints_Per_Department AS
SELECT d.department_name, COUNT(c.complaint_id) AS total_complaints
FROM Complaint c
JOIN Department d ON c.department_id = d.department_id
GROUP BY d.department_name;


CREATE VIEW Monthly_Complaint_Trend AS
SELECT MONTH(c.created_at) AS month, COUNT(*) AS complaints_count
FROM Complaint c
GROUP BY MONTH(c.created_at)
ORDER BY month;



SELECT u.name AS user_name, c.description AS complaint_desc, 
       d.department_name, s.name AS staff_name, cs.status_name
FROM Complaint c
JOIN User1 u ON c.user_id = u.user_id
JOIN Department d ON c.department_id = d.department_id
JOIN Assignment a ON c.complaint_id = a.complaint_id
JOIN Staff s ON a.staff_id = s.staff_id
JOIN Complaint_Status cs ON c.status_id = cs.status_id;



SELECT d.department_name, COUNT(c.complaint_id) AS total_complaints
FROM Complaint c
JOIN Department d ON c.department_id = d.department_id
GROUP BY d.department_name
HAVING COUNT(c.complaint_id) > 2;


SELECT c.complaint_id, c.description,
       CASE 
           WHEN cat.category_name IN ('Garbage', 'Streetlight') THEN 'Minor'
           WHEN cat.category_name IN ('Pothole', 'Water Leakage') THEN 'Major'
           ELSE 'Other'
       END AS complaint_severity
FROM Complaint c
JOIN Complaint_Category cat ON c.category_id = cat.category_id;


SELECT u.user_id, u.name, COUNT(c.complaint_id) AS user_complaints
FROM User1 u
JOIN Complaint c ON u.user_id = c.user_id
GROUP BY u.user_id, u.name
HAVING COUNT(c.complaint_id) > (
    SELECT AVG(user_complaints) 
    FROM (
        SELECT COUNT(c2.complaint_id) AS user_complaints
        FROM Complaint c2
        GROUP BY c2.user_id
    ) AS subquery
);

SELECT s.staff_id, s.name,
       COUNT(c.complaint_id) AS resolved_count,
       RANK() OVER (ORDER BY COUNT(c.complaint_id) DESC) AS rank_position
FROM Staff s
JOIN Assignment a ON s.staff_id = a.staff_id
JOIN Complaint c ON a.complaint_id = c.complaint_id
JOIN Complaint_Status cs ON c.status_id = cs.status_id
WHERE cs.status_name = 'Resolved'
GROUP BY s.staff_id, s.name;



DELIMITER //
CREATE PROCEDURE GetComplaintsByDepartment(IN dept_name VARCHAR(100))
BEGIN
    SELECT c.complaint_id, c.description, cs.status_name
    FROM Complaint c
    JOIN Department d ON c.department_id = d.department_id
    JOIN Complaint_Status cs ON c.status_id = cs.status_id
    WHERE d.department_name = dept_name;
END //
DELIMITER ;

CALL GetComplaintsByDepartment('Roads');


DELIMITER //
CREATE FUNCTION AvgComplaintRating(comp_id INT)
RETURNS DECIMAL(3,2)
DETERMINISTIC
BEGIN
    DECLARE avg_rating DECIMAL(3,2);
    SELECT AVG(rating) INTO avg_rating
    FROM Feedback
    WHERE complaint_id = comp_id;
    RETURN avg_rating;
END //
DELIMITER ;
