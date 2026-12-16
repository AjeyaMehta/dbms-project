-- =====================================================================
-- Football Club Management System (FCMS)
-- Author: Ajeya Mehta | Roll No. 2510993618 | Section G12
-- Run in MySQL Workbench or the MySQL command-line client (MySQL 8.0+)
-- =====================================================================

-- To start fresh, uncomment the next line (this deletes existing data):
-- DROP DATABASE IF EXISTS football_club;

CREATE DATABASE IF NOT EXISTS football_club;
USE football_club;

-- =====================================================================
-- 1. TABLES
-- =====================================================================

CREATE TABLE team (
    TeamID    INT PRIMARY KEY AUTO_INCREMENT,
    TeamName  VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE player_position (
    PositionCode  CHAR(2) PRIMARY KEY,
    PositionName  VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE coach (
    CoachID         INT PRIMARY KEY AUTO_INCREMENT,
    CoachName       VARCHAR(60) NOT NULL,
    CoachSpecialty  VARCHAR(40) NOT NULL
);

CREATE TABLE stadium (
    StadiumID        INT PRIMARY KEY AUTO_INCREMENT,
    StadiumName      VARCHAR(80) NOT NULL UNIQUE,
    StadiumCity      VARCHAR(50) NOT NULL,
    StadiumCapacity  INT NOT NULL CHECK (StadiumCapacity > 0)
);

CREATE TABLE competition (
    CompetitionID    INT PRIMARY KEY AUTO_INCREMENT,
    CompetitionName  VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE player (
    PlayerID      INT PRIMARY KEY AUTO_INCREMENT,
    PlayerName    VARCHAR(60) NOT NULL,
    DOB           DATE NOT NULL,
    Nationality   VARCHAR(40) NOT NULL DEFAULT 'India',
    PositionCode  CHAR(2) NOT NULL,
    JerseyNo      TINYINT NOT NULL CHECK (JerseyNo BETWEEN 1 AND 99),
    CoachID       INT NOT NULL,
    TeamID        INT NOT NULL,
    Salary        DECIMAL(12,2) NOT NULL CHECK (Salary > 0),
    Status        VARCHAR(15) NOT NULL DEFAULT 'Active',
    UNIQUE (TeamID, JerseyNo),
    FOREIGN KEY (PositionCode) REFERENCES player_position(PositionCode),
    FOREIGN KEY (CoachID)      REFERENCES coach(CoachID),
    FOREIGN KEY (TeamID)       REFERENCES team(TeamID)
);

CREATE TABLE football_match (
    MatchID        INT PRIMARY KEY AUTO_INCREMENT,
    MatchDate      DATE NOT NULL,
    OpponentName   VARCHAR(60) NOT NULL,
    StadiumID      INT NOT NULL,
    CompetitionID  INT NOT NULL,
    FOREIGN KEY (StadiumID)     REFERENCES stadium(StadiumID),
    FOREIGN KEY (CompetitionID) REFERENCES competition(CompetitionID)
);

CREATE TABLE appearance (
    PlayerID       INT NOT NULL,
    MatchID        INT NOT NULL,
    Goals          INT NOT NULL DEFAULT 0 CHECK (Goals >= 0),
    MinutesPlayed  INT NOT NULL DEFAULT 0 CHECK (MinutesPlayed BETWEEN 0 AND 120),
    YellowCards    TINYINT NOT NULL DEFAULT 0 CHECK (YellowCards BETWEEN 0 AND 2),
    Assists        INT NOT NULL DEFAULT 0 CHECK (Assists >= 0),
    PRIMARY KEY (PlayerID, MatchID),
    FOREIGN KEY (PlayerID) REFERENCES player(PlayerID),
    FOREIGN KEY (MatchID)  REFERENCES football_match(MatchID)
);

CREATE TABLE contract (
    ContractID  INT PRIMARY KEY AUTO_INCREMENT,
    PlayerID    INT NOT NULL,
    StartDate   DATE NOT NULL,
    EndDate     DATE NOT NULL,
    CHECK (EndDate >= StartDate),
    FOREIGN KEY (PlayerID) REFERENCES player(PlayerID)
);

CREATE TABLE player_summary (
    PlayerID       INT PRIMARY KEY,
    MatchesPlayed  INT NOT NULL DEFAULT 0,
    TotalGoals     INT NOT NULL DEFAULT 0,
    TotalAssists   INT NOT NULL DEFAULT 0,
    Rating         VARCHAR(15) NOT NULL,
    UpdatedOn      DATETIME,
    FOREIGN KEY (PlayerID) REFERENCES player(PlayerID)
);

CREATE TABLE contract_alert (
    AlertID    INT PRIMARY KEY AUTO_INCREMENT,
    PlayerID   INT NOT NULL,
    EndDate    DATE NOT NULL,
    DaysLeft   INT NOT NULL,
    Message    VARCHAR(150) NOT NULL,
    CreatedOn  DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (PlayerID) REFERENCES player(PlayerID)
);

CREATE TABLE salary_audit (
    AuditID    INT PRIMARY KEY AUTO_INCREMENT,
    PlayerID   INT NOT NULL,
    OldSalary  DECIMAL(12,2) NOT NULL,
    NewSalary  DECIMAL(12,2) NOT NULL,
    ChangedOn  DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (PlayerID) REFERENCES player(PlayerID)
);

-- =====================================================================
-- 2. SAMPLE DATA
-- =====================================================================

INSERT INTO team (TeamName) VALUES
('Royal City FC'), ('Rovers United');

INSERT INTO player_position VALUES
('GK', 'Goalkeeper'), ('DF', 'Defender'),
('MF', 'Midfielder'), ('FW', 'Forward');

INSERT INTO coach (CoachName, CoachSpecialty) VALUES
('Rahul Verma',   'Goalkeeping'),
('Daniel Brooks', 'Defence'),
('Luis Fernandez','Attack');

INSERT INTO stadium (StadiumName, StadiumCity, StadiumCapacity) VALUES
('Royal City Arena',     'Chandigarh', 45000),
('Northern Park Stadium','Delhi',      60000),
('Coastal Dome',         'Mumbai',     52000);

INSERT INTO competition (CompetitionName) VALUES
('Premier League'), ('National Cup'), ('Continental Champions Cup');

INSERT INTO player (PlayerName, DOB, Nationality, PositionCode, JerseyNo, CoachID, TeamID, Salary, Status) VALUES
('Arjun Singh',   '1998-03-14', 'India',     'GK', 1,  1, 1, 380000, 'Active'),
('Marco Silva',   '1996-07-21', 'Portugal',  'DF', 4,  2, 1, 350000, 'Active'),
('Kabir Khan',    '2000-11-02', 'India',     'DF', 5,  2, 1, 330000, 'Active'),
('Lucas Moreau',  '1997-05-30', 'France',    'MF', 8,  3, 1, 420000, 'Active'),
('Diego Alvarez', '1995-09-09', 'Argentina', 'FW', 9,  3, 1, 500000, 'Active'),
('Rohan Mehra',   '2001-01-25', 'India',     'FW', 11, 3, 1, 300000, 'Active');

INSERT INTO football_match (MatchDate, OpponentName, StadiumID, CompetitionID) VALUES
('2026-08-15', 'Metro Rovers',     1, 1),
('2026-08-29', 'Harbor City',      3, 1),
('2026-09-12', 'Capital Strikers', 2, 2);

INSERT INTO appearance (PlayerID, MatchID, Goals, MinutesPlayed, YellowCards, Assists) VALUES
(1, 1, 0, 90, 0, 0), (2, 1, 0, 90, 1, 0), (4, 1, 1, 90, 0, 0),
(5, 1, 2, 85, 0, 0), (6, 1, 0,  5, 0, 0),
(1, 2, 0, 90, 0, 0), (3, 2, 0, 90, 1, 0), (4, 2, 0, 90, 0, 1),
(5, 2, 1, 90, 0, 0), (6, 2, 1, 45, 0, 0),
(2, 3, 0, 90, 0, 0), (5, 3, 1, 120, 1, 0);

INSERT INTO contract (PlayerID, StartDate, EndDate) VALUES
(1, '2024-01-01', '2027-12-31'),
(2, '2023-01-01', DATE_ADD(CURDATE(), INTERVAL 20 DAY)),
(3, '2022-06-01', DATE_ADD(CURDATE(), INTERVAL 75 DAY)),
(4, '2021-06-01', DATE_SUB(CURDATE(), INTERVAL 10 DAY));

-- =====================================================================
-- 3. STORED FUNCTIONS
-- =====================================================================

DELIMITER $$

CREATE FUNCTION fn_player_age(p_dob DATE)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    IF p_dob IS NULL OR p_dob > CURDATE() THEN
        RETURN -1;
    END IF;
    RETURN TIMESTAMPDIFF(YEAR, p_dob, CURDATE());
END$$

CREATE FUNCTION fn_goal_contribution(p_player_id INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_matches INT DEFAULT 0;
    DECLARE v_total   INT DEFAULT 0;

    SELECT COUNT(*), COALESCE(SUM(Goals + Assists), 0)
      INTO v_matches, v_total
      FROM appearance
     WHERE PlayerID = p_player_id;

    IF v_matches = 0 THEN
        RETURN 0;
    END IF;
    RETURN ROUND(v_total / v_matches, 2);
END$$

-- =====================================================================
-- 4. STORED PROCEDURES
-- =====================================================================

CREATE PROCEDURE sp_register_player(
    IN  p_name        VARCHAR(60),
    IN  p_dob         DATE,
    IN  p_nationality VARCHAR(40),
    IN  p_position    CHAR(2),
    IN  p_jersey      INT,
    IN  p_coach       INT,
    IN  p_team        INT,
    IN  p_salary      DECIMAL(12,2),
    OUT p_new_id      INT,
    OUT p_msg         VARCHAR(150)
)
BEGIN
    DECLARE v_err VARCHAR(120);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_new_id = NULL;
        SET p_msg = CONCAT('Registration failed: ', v_err);
    END;

    START TRANSACTION;

    IF p_salary IS NULL OR p_salary <= 0 OR fn_player_age(p_dob) < 16 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid salary or player must be at least 16';
    END IF;

    IF EXISTS (SELECT 1 FROM player WHERE TeamID = p_team AND JerseyNo = p_jersey) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Jersey number already used by this team';
    END IF;

    INSERT INTO player (PlayerName, DOB, Nationality, PositionCode, JerseyNo,
                        CoachID, TeamID, Salary, Status)
    VALUES (p_name, p_dob, p_nationality, p_position, p_jersey,
            p_coach, p_team, p_salary, 'Active');

    SET p_new_id = LAST_INSERT_ID();

    INSERT INTO player_summary (PlayerID, MatchesPlayed, TotalGoals, TotalAssists, Rating, UpdatedOn)
    VALUES (p_new_id, 0, 0, 0, 'New', NOW());

    COMMIT;
    SET p_msg = 'Player registered successfully';
END$$

CREATE PROCEDURE sp_transfer_player(
    IN  p_player_id  INT,
    IN  p_new_team   INT,
    IN  p_new_jersey INT,
    OUT p_status     VARCHAR(150)
)
BEGIN
    DECLARE v_old_team INT DEFAULT NULL;
    DECLARE v_err      VARCHAR(120);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_old_team = NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_status = CONCAT('Transfer failed: ', v_err);
    END;

    START TRANSACTION;

    SELECT TeamID INTO v_old_team
      FROM player
     WHERE PlayerID = p_player_id
       FOR UPDATE;

    IF v_old_team IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Player not found';
    END IF;

    IF v_old_team = p_new_team THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Player is already in this team';
    END IF;

    IF EXISTS (SELECT 1 FROM player WHERE TeamID = p_new_team AND JerseyNo = p_new_jersey) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jersey number already used by destination team';
    END IF;

    UPDATE player
       SET TeamID = p_new_team, JerseyNo = p_new_jersey
     WHERE PlayerID = p_player_id;

    COMMIT;
    SET p_status = CONCAT('Player ', p_player_id, ' transferred from team ',
                          v_old_team, ' to team ', p_new_team);
END$$

-- =====================================================================
-- 5. CURSOR-BASED PROCEDURES
-- =====================================================================

CREATE PROCEDURE sp_update_player_summary()
BEGIN
    DECLARE v_id      INT;
    DECLARE v_done    INT DEFAULT 0;
    DECLARE v_matches INT;
    DECLARE v_goals   INT;
    DECLARE v_assists INT;
    DECLARE v_rating  VARCHAR(15);
    DECLARE v_err     VARCHAR(150);

    DECLARE cur_players CURSOR FOR
        SELECT PlayerID FROM player WHERE Status = 'Active';

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    OPEN cur_players;

    player_loop: LOOP
        FETCH cur_players INTO v_id;
        IF v_done = 1 THEN
            LEAVE player_loop;
        END IF;

        SELECT COUNT(*), COALESCE(SUM(Goals), 0), COALESCE(SUM(Assists), 0)
          INTO v_matches, v_goals, v_assists
          FROM appearance
         WHERE PlayerID = v_id;

        SET v_rating = CASE
            WHEN v_matches = 0                  THEN 'No Data'
            WHEN fn_goal_contribution(v_id) >= 2 THEN 'Excellent'
            WHEN fn_goal_contribution(v_id) >= 1 THEN 'Good'
            ELSE 'Average'
        END;

        INSERT INTO player_summary (PlayerID, MatchesPlayed, TotalGoals, TotalAssists, Rating, UpdatedOn)
        VALUES (v_id, v_matches, v_goals, v_assists, v_rating, NOW())
        ON DUPLICATE KEY UPDATE
            MatchesPlayed = VALUES(MatchesPlayed),
            TotalGoals    = VALUES(TotalGoals),
            TotalAssists  = VALUES(TotalAssists),
            Rating        = VALUES(Rating),
            UpdatedOn     = VALUES(UpdatedOn);
    END LOOP;

    CLOSE cur_players;
    COMMIT;
END$$

CREATE PROCEDURE sp_contract_expiry_alerts(IN p_days INT)
BEGIN
    DECLARE v_pid   INT;
    DECLARE v_end   DATE;
    DECLARE v_left  INT;
    DECLARE v_done  INT DEFAULT 0;
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_err   VARCHAR(150);

    DECLARE cur_contracts CURSOR FOR
        SELECT PlayerID, EndDate, DATEDIFF(EndDate, CURDATE())
          FROM contract
         WHERE EndDate <= DATE_ADD(CURDATE(), INTERVAL p_days DAY);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_days IS NULL OR p_days < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Days must be zero or positive';
    END IF;

    START TRANSACTION;
    DELETE FROM contract_alert;

    OPEN cur_contracts;
    alert_loop: LOOP
        FETCH cur_contracts INTO v_pid, v_end, v_left;
        IF v_done = 1 THEN
            LEAVE alert_loop;
        END IF;

        INSERT INTO contract_alert (PlayerID, EndDate, DaysLeft, Message)
        VALUES (v_pid, v_end, v_left,
                IF(v_left < 0, 'Contract EXPIRED',
                   CONCAT('Contract expires in ', v_left, ' days')));

        SET v_count = v_count + 1;
    END LOOP;
    CLOSE cur_contracts;

    COMMIT;
    SELECT CONCAT(v_count, ' alert(s) generated') AS Result;
END$$

-- =====================================================================
-- 6. TRIGGERS
-- =====================================================================

CREATE TRIGGER trg_validate_appearance
BEFORE INSERT ON appearance
FOR EACH ROW
BEGIN
    IF NEW.Goals < 0 OR NEW.Assists < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Goals and assists cannot be negative';
    END IF;
    IF NEW.MinutesPlayed < 0 OR NEW.MinutesPlayed > 120 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Minutes played must be between 0 and 120';
    END IF;
    IF NEW.YellowCards < 0 OR NEW.YellowCards > 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Yellow cards must be between 0 and 2';
    END IF;
END$$

CREATE TRIGGER trg_salary_audit
BEFORE UPDATE ON player
FOR EACH ROW
BEGIN
    IF NEW.Salary <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Salary must be greater than zero';
    END IF;
    IF NEW.Salary <> OLD.Salary THEN
        INSERT INTO salary_audit (PlayerID, OldSalary, NewSalary)
        VALUES (OLD.PlayerID, OLD.Salary, NEW.Salary);
    END IF;
END$$

DELIMITER ;

-- =====================================================================
-- 7. VERIFICATION AND TESTS
-- =====================================================================

-- 7.1 Structure
SHOW TABLES;
DESCRIBE player;
DESCRIBE appearance;

-- 7.2 Players with position, coach and team
SELECT p.PlayerID, p.PlayerName, p.JerseyNo, pp.PositionName, c.CoachName, t.TeamName
  FROM player p
  JOIN player_position pp ON p.PositionCode = pp.PositionCode
  JOIN coach c            ON p.CoachID = c.CoachID
  JOIN team t             ON p.TeamID = t.TeamID
 ORDER BY p.PlayerID;

-- 7.3 Match sheet
SELECT m.MatchID, m.MatchDate, m.OpponentName, s.StadiumName, s.StadiumCity, c.CompetitionName
  FROM football_match m
  JOIN stadium s     ON m.StadiumID = s.StadiumID
  JOIN competition c ON m.CompetitionID = c.CompetitionID
 ORDER BY m.MatchDate;

-- 7.4 Performance across matches
SELECT p.PlayerName, m.MatchDate, m.OpponentName, a.Goals, a.Assists, a.MinutesPlayed, a.YellowCards
  FROM appearance a
  JOIN player p          ON a.PlayerID = p.PlayerID
  JOIN football_match m  ON a.MatchID = m.MatchID
 ORDER BY m.MatchDate, p.PlayerName;

-- 7.5 Total goals per player (includes zero-goal players)
SELECT p.PlayerName, COALESCE(SUM(a.Goals), 0) AS TotalGoals
  FROM player p
  LEFT JOIN appearance a ON p.PlayerID = a.PlayerID
 GROUP BY p.PlayerID, p.PlayerName
 ORDER BY TotalGoals DESC;

-- 7.6 Players per coach
SELECT c.CoachName, COUNT(p.PlayerID) AS PlayersCoached
  FROM coach c
  LEFT JOIN player p ON c.CoachID = p.CoachID
 GROUP BY c.CoachID, c.CoachName;

-- 7.7 Lossless join check (should equal the appearance count)
SELECT COUNT(*) AS ReconstructedRows
  FROM appearance a
  JOIN player p          ON a.PlayerID = p.PlayerID
  JOIN player_position pp ON p.PositionCode = pp.PositionCode
  JOIN coach c           ON p.CoachID = c.CoachID
  JOIN football_match m  ON a.MatchID = m.MatchID
  JOIN stadium s         ON m.StadiumID = s.StadiumID
  JOIN competition comp  ON m.CompetitionID = comp.CompetitionID;

SELECT COUNT(*) AS AppearanceCount FROM appearance;

-- 7.8 Functions
SELECT PlayerName, fn_player_age(DOB) AS Age FROM player;
SELECT PlayerName, fn_goal_contribution(PlayerID) AS Contribution FROM player;

-- 7.9 Register a player
CALL sp_register_player('Ishaan Verma', '2004-05-10', 'India', 'FW', 17, 3, 1, 300000,
                        @new_id, @message);
SELECT @new_id, @message;

-- 7.10 Transfer a player
CALL sp_transfer_player(3, 2, 15, @transfer_status);
SELECT @transfer_status;

-- 7.11 Cursor procedures
CALL sp_update_player_summary();
SELECT * FROM player_summary;

CALL sp_contract_expiry_alerts(90);
SELECT * FROM contract_alert;

-- 7.12 Trigger tests
-- Valid appearance (accepted)
INSERT INTO appearance (PlayerID, MatchID, Goals, MinutesPlayed, YellowCards, Assists)
VALUES (3, 2, 0, 90, 0, 1);

-- Valid salary change (accepted, writes to salary_audit)
UPDATE player SET Salary = 550000 WHERE PlayerID = 5;
SELECT * FROM salary_audit;

-- Invalid tests: each one is EXPECTED to fail with an error.
-- Uncomment one at a time to demonstrate the rejection.
-- INSERT INTO appearance (PlayerID, MatchID, Goals, MinutesPlayed, YellowCards, Assists)
-- VALUES (3, 3, 0, 150, 0, 0);          -- Minutes > 120, rejected by trigger
-- UPDATE player SET Salary = -5 WHERE PlayerID = 5;   -- Invalid salary, rejected by trigger
-- CALL sp_contract_expiry_alerts(-5);   -- Negative window, custom SQLSTATE 45000 error

-- Final summary check
SELECT p.PlayerName,
       COALESCE(SUM(a.Goals), 0)   AS Goals,
       COALESCE(SUM(a.Assists), 0) AS Assists
  FROM player p
  LEFT JOIN appearance a ON p.PlayerID = a.PlayerID
 GROUP BY p.PlayerID, p.PlayerName;
