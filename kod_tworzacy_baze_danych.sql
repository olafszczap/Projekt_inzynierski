-- Tworzenie bazy danych
CREATE DATABASE RecruitmentDB;
GO

USE RecruitmentDB;
GO

-- Tabela: personal_data
CREATE TABLE personal_data (
    id INT IDENTITY(1,1) PRIMARY KEY,
    first_name NVARCHAR(100) NOT NULL,
    last_name NVARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender NVARCHAR(10),
    nationality NVARCHAR(50),
    additional_nationality NVARCHAR(50) NULL,
    education_level NVARCHAR(50)
);

-- Tabela: contact_details
CREATE TABLE contact_details (
    contact_id INT IDENTITY(1,1) PRIMARY KEY,
    personal_data_id INT NOT NULL,
    telephone_number NVARCHAR(20) NOT NULL UNIQUE,
    email NVARCHAR(150) NOT NULL UNIQUE,
    city NVARCHAR(100),
    country NVARCHAR(100),
    FOREIGN KEY (personal_data_id) REFERENCES personal_data(id)
);

-- Tabela: corporate_data
CREATE TABLE corporate_data (
    corporate_id INT IDENTITY(1,1) PRIMARY KEY,
    personal_data_id INT NOT NULL,
    education_relevancy NVARCHAR(50),
    years_of_experience INT,
    number_of_companies INT,
    corporate_category NVARCHAR(50),
    number_of_applications INT,
    current_position_title NVARCHAR(150),
    FOREIGN KEY (personal_data_id) REFERENCES personal_data(id)
);

-- Tabela: previous_applications (dokumentowa)
CREATE TABLE previous_applications (
    application_id INT IDENTITY(1,1) PRIMARY KEY,
    personal_data_id INT NOT NULL,
    previous_applications NVARCHAR(MAX) CHECK (ISJSON(previous_applications) > 0),
    FOREIGN KEY (personal_data_id) REFERENCES personal_data(id)
);

-- Tabela: skills (dokumentowa, rozdzielone kolumny JSON)
CREATE TABLE skills (
    skill_id INT IDENTITY(1,1) PRIMARY KEY,
    personal_data_id INT NOT NULL,
    soft_skills NVARCHAR(MAX) CHECK (ISJSON(soft_skills) > 0),
    hard_skills NVARCHAR(MAX) CHECK (ISJSON(hard_skills) > 0),
    languages NVARCHAR(MAX) CHECK (ISJSON(languages) > 0),
    FOREIGN KEY (personal_data_id) REFERENCES personal_data(id)
);

-- Tabela: notes (dokumentowa, rozdzielone kolumny JSON)
CREATE TABLE notes (
    note_id INT IDENTITY(1,1) PRIMARY KEY,
    personal_data_id INT NOT NULL,
    recruiter_notes NVARCHAR(MAX) CHECK (ISJSON(recruiter_notes) > 0),
    manager_notes NVARCHAR(MAX) CHECK (ISJSON(manager_notes) > 0),
    FOREIGN KEY (personal_data_id) REFERENCES personal_data(id)
);

-- Tabela: transaction_log (dziennik transakcyjny)
CREATE TABLE transaction_log (
    log_id INT IDENTITY(1,1) PRIMARY KEY,
    table_name NVARCHAR(100) NOT NULL,
    operation NVARCHAR(50) NOT NULL, -- INSERT, UPDATE, DELETE
    record_id INT NOT NULL, -- ID rekordu, którego dotyczy operacja
    timestamp DATETIME DEFAULT GETDATE(),
    details NVARCHAR(MAX) -- Szczegó³y operacji (opcjonalnie)
);

-- Wyzwalacze dla personal_data
CREATE TRIGGER trg_insert_personal_data
ON personal_data
AFTER INSERT
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'personal_data', 'INSERT', id, CONCAT('Dodano rekord: ', first_name, ' ', last_name)
    FROM inserted;
END;
GO

CREATE TRIGGER trg_update_personal_data
ON personal_data
AFTER UPDATE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'personal_data', 'UPDATE', id, 'Zaktualizowano rekord'
    FROM inserted;
END;
GO

CREATE TRIGGER trg_delete_personal_data
ON personal_data
AFTER DELETE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'personal_data', 'DELETE', id, 'Usuniêto rekord'
    FROM deleted;
END;
GO

-- Wyzwalacze dla contact_details
CREATE TRIGGER trg_insert_contact_details
ON contact_details
AFTER INSERT
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'contact_details', 'INSERT', contact_id, CONCAT('Dodano rekord o ID: ', contact_id)
    FROM inserted;
END;
GO

CREATE TRIGGER trg_update_contact_details
ON contact_details
AFTER UPDATE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'contact_details', 'UPDATE', contact_id, 'Zaktualizowano rekord'
    FROM inserted;
END;
GO

CREATE TRIGGER trg_delete_contact_details
ON contact_details
AFTER DELETE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'contact_details', 'DELETE', contact_id, 'Usuniêto rekord'
    FROM deleted;
END;
GO


-- Wyzwalacze dla corporate_data
CREATE TRIGGER trg_insert_corporate_data
ON corporate_data
AFTER INSERT
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'corporate_data', 'INSERT', corporate_id, CONCAT('Dodano rekord o ID: ', corporate_id)
    FROM inserted;
END;
GO

CREATE TRIGGER trg_update_corporate_data
ON corporate_data
AFTER UPDATE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'corporate_data', 'UPDATE', corporate_id, 'Zaktualizowano rekord'
    FROM inserted;
END;
GO

CREATE TRIGGER trg_delete_corporate_data
ON corporate_data
AFTER DELETE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'corporate_data', 'DELETE', corporate_id, 'Usuniêto rekord'
    FROM deleted;
END;
GO

-- Wyzwalacze dla previous_applications
CREATE TRIGGER trg_insert_previous_applications
ON previous_applications
AFTER INSERT
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'previous_applications', 'INSERT', application_id, CONCAT('Dodano rekord o ID: ', application_id)
    FROM inserted;
END;
GO

CREATE TRIGGER trg_update_previous_applications
ON previous_applications
AFTER UPDATE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'previous_applications', 'UPDATE', application_id, 'Zaktualizowano rekord'
    FROM inserted;
END;
GO

CREATE TRIGGER trg_delete_previous_applications
ON previous_applications
AFTER DELETE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'previous_applications', 'DELETE', application_id, 'Usuniêto rekord'
    FROM deleted;
END;
GO

-- Wyzwalacze dla skills
CREATE TRIGGER trg_insert_skills
ON skills
AFTER INSERT
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'skills', 'INSERT', skill_id, CONCAT('Dodano rekord o ID: ', skill_id)
    FROM inserted;
END;
GO

CREATE TRIGGER trg_update_skills
ON skills
AFTER UPDATE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'skills', 'UPDATE', skill_id, 'Zaktualizowano rekord'
    FROM inserted;
END;
GO

CREATE TRIGGER trg_delete_skills
ON skills
AFTER DELETE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'skills', 'DELETE', skill_id, 'Usuniêto rekord'
    FROM deleted;
END;
GO

-- Wyzwalacze dla notes
CREATE TRIGGER trg_insert_notes
ON notes
AFTER INSERT
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'notes', 'INSERT', note_id, CONCAT('Dodano rekord o ID: ', note_id)
    FROM inserted;
END;
GO

CREATE TRIGGER trg_update_notes
ON notes
AFTER UPDATE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'notes', 'UPDATE', note_id, 'Zaktualizowano rekord'
    FROM inserted;
END;
GO

CREATE TRIGGER trg_delete_notes
ON notes
AFTER DELETE
AS
BEGIN
    INSERT INTO transaction_log (table_name, operation, record_id, details)
    SELECT 'notes', 'DELETE', note_id, 'Usuniêto rekord'
    FROM deleted;
END;
GO

-- Indeksy dla czêsto u¿ywanych kolumn w tabelach relacyjnych
CREATE INDEX idx_current_position_title ON corporate_data(current_position_title);
CREATE INDEX idx_corporate_category ON corporate_data(corporate_category);
CREATE INDEX idx_years_of_experience ON corporate_data(years_of_experience);
CREATE INDEX idx_education_level ON personal_data(education_level);
CREATE INDEX idx_country ON contact_details(country);


-- Procedura 'RODO' - usuwa dane kandydata po up³yniêciu 3 lat od ostatniego dodania waroœci do kolumny previous_applications

IF OBJECT_ID('dbo.sp_purge_candidates_by_prevapps_only','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_purge_candidates_by_prevapps_only;
GO

CREATE PROCEDURE dbo.sp_purge_candidates_by_prevapps_only
AS
BEGIN
    SET NOCOUNT ON;

    -- Tworzenie tymczasowej tabeli #expired do przechowywania kandydatów przeznaczonych do usuniêcia po to, aby mo¿na by³o wykonaæ kilka DELETE pod rz¹d
    IF OBJECT_ID('tempdb..#expired') IS NOT NULL DROP TABLE #expired;

    SELECT la.personal_data_id
    INTO #expired
    FROM (
        SELECT pa.personal_data_id,
               MAX(tl.[timestamp]) AS last_insert_ts
        FROM dbo.previous_applications AS pa
        JOIN dbo.transaction_log AS tl
          ON tl.record_id = pa.application_id
         AND tl.table_name = N'previous_applications'
         AND tl.operation  = N'INSERT'
        GROUP BY pa.personal_data_id
    ) AS la
    WHERE DATEADD(year, 3, la.last_insert_ts) <= GETDATE();

    -- Je¿eli nie ma kandydatów do usuniêcia
    IF NOT EXISTS (SELECT 1 FROM #expired)
        RETURN;

    -- Usuwanie kandydatów najpierw z tabel dodatkowch, zostawiaj¹c tabelê centraln¹ perdonal_data na sam koniec
    DELETE n   FROM dbo.notes                 AS n  JOIN #expired e ON e.personal_data_id = n.personal_data_id;
    DELETE s   FROM dbo.skills                AS s  JOIN #expired e ON e.personal_data_id = s.personal_data_id;
    DELETE pa  FROM dbo.previous_applications AS pa JOIN #expired e ON e.personal_data_id = pa.personal_data_id;
    DELETE cd  FROM dbo.contact_details       AS cd JOIN #expired e ON e.personal_data_id = cd.personal_data_id;
    DELETE c   FROM dbo.corporate_data        AS c  JOIN #expired e ON e.personal_data_id = c.personal_data_id;
    DELETE pd  FROM dbo.personal_data         AS pd JOIN #expired e ON e.personal_data_id = pd.id;
END;
GO


-- Harmonogram zadania dla SQL Server Agent - wywo³uje procedurê RODO codziennie o 2:30
DECLARE @job_name sysname = N'Purge by prevapps (3-year retention)';

IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = @job_name)
BEGIN
    EXEC msdb.dbo.sp_delete_job @job_name = @job_name;
END
GO

DECLARE @jobId UNIQUEIDENTIFIER;
EXEC msdb.dbo.sp_add_job
    @job_name = N'Purge by prevapps (3-year retention)',
    @enabled = 1,
    @description = N'Deleting records of candidates after 3 years',
    @owner_login_name = N'sa',         
    @job_id = @jobId OUTPUT;

EXEC msdb.dbo.sp_add_jobstep
    @job_id = @jobId,
    @step_name = N'Run purge proc',
    @subsystem = N'TSQL',
    @command = N'EXEC dbo.sp_purge_candidates_by_prevapps_only;',
    @database_name = N'RecruitmentDB',  
    @on_success_action = 1,
    @on_fail_action = 2;

EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'Daily 02:30',
    @freq_type = 4,          
    @freq_interval = 1,
    @active_start_time = 023000; 

EXEC msdb.dbo.sp_attach_schedule
    @job_id = @jobId,
    @schedule_name = N'Daily 02:30';

EXEC msdb.dbo.sp_add_jobserver
    @job_id = @jobId;
GO