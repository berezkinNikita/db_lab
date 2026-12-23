
USE score_lab;
SET @sid = 1;
SET @name = NULL, @major = NULL;

SELECT sname, major INTO @name, @major
FROM students WHERE sid = @sid;
SELECT @sid AS sid, @name AS student_name, @major AS major;

SET @sid = 999;
SELECT sname, major INTO @name, @major
FROM students WHERE sid = @sid;
SHOW WARNINGS;

SELECT @sid AS requested_id, @name AS old_name, @major AS old_major;

DELIMITER //
CREATE PROCEDURE e12_lookup(IN p_sid INT)
BEGIN
    DECLARE v_name VARCHAR(40);
    DECLARE v_major VARCHAR(40);
    DECLARE v_found BOOLEAN DEFAULT TRUE;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = FALSE;

    SELECT sname, major INTO v_name, v_major
    FROM students WHERE sid = p_sid;
    IF v_found THEN
        SELECT p_sid AS sid, v_name AS student_name, v_major AS major;
    ELSE
        SELECT p_sid AS sid, 'Student not found' AS message;
    END IF;
END //
DELIMITER ;

CALL e12_lookup(1);

CALL e12_lookup(999);

SELECT sid, score FROM scores WHERE cid = 101 ORDER BY sid;

DELIMITER //
CREATE PROCEDURE e12_course(IN p_cid INT)
BEGIN
    DECLARE done BOOLEAN DEFAULT FALSE;
    DECLARE grade DECIMAL(5,2);
    DECLARE n INT DEFAULT 0;
    DECLARE graded INT DEFAULT 0;
    DECLARE points DECIMAL(12,2) DEFAULT 0;
    DECLARE cur CURSOR FOR
        SELECT score FROM scores WHERE cid = p_cid ORDER BY sid;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN cur;
    read_scores: LOOP
        FETCH cur INTO grade;
        IF done THEN
            LEAVE read_scores;
        END IF;
        SET n = n + 1;
        IF grade IS NOT NULL THEN
            SET graded = graded + 1;
            SET points = points + grade;
        END IF;
    END LOOP;
    CLOSE cur;
    SELECT p_cid AS cid, n AS fetched_rows,
           graded AS graded_rows, points AS total_points;
END //
DELIMITER ;

CALL e12_course(101);

CALL e12_course(999);

SELECT COUNT(*) AS practice_rows FROM scores
WHERE sid = 1 AND cid = 102;

DELIMITER //
CREATE PROCEDURE e12_practice(IN p_grade DECIMAL(5,2))
BEGIN
    DECLARE added, changed, removed INT;
    DECLARE first_grade, last_grade DECIMAL(5,2);

    INSERT INTO scores (sid, cid, score) VALUES (1, 102, p_grade);
    SET added = ROW_COUNT();
    SELECT score INTO first_grade FROM scores
    WHERE sid = 1 AND cid = 102;

    UPDATE scores SET score = 88.00 WHERE sid = 1 AND cid = 102;
    SET changed = ROW_COUNT();
    SELECT score INTO last_grade FROM scores
    WHERE sid = 1 AND cid = 102;

    DELETE FROM scores WHERE sid = 1 AND cid = 102;
    SET removed = ROW_COUNT();
    SELECT added, first_grade, changed, last_grade, removed;
END //
DELIMITER ;

START TRANSACTION;
CALL e12_practice(84.00);
ROLLBACK;

SELECT COUNT(*) AS practice_rows FROM scores
WHERE sid = 1 AND cid = 102;

SELECT * FROM score_lab.students;