/*
  ClinicFlow | Academic logical database schema
  Target: Microsoft SQL Server 2016+ (T-SQL)
  Run once in a NEW, empty database named ClinicFlow, selected in SSMS.
  Example (execute separately if needed): CREATE DATABASE ClinicFlow;
  This script creates tables, constraints, indexes and reference specialties.
  It does not deploy a backend, create real accounts or connect the prototype.
  The application layer is responsible for authorization and time-dependent
  business rules; see system-scope.md and system-architecture.md.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.Users (
        UserId       int IDENTITY(1,1) NOT NULL,
        FullName     nvarchar(120) NOT NULL,
        Email        nvarchar(254) COLLATE Latin1_General_100_CI_AS NOT NULL,
        PasswordHash nvarchar(512) NOT NULL,
        Role         varchar(7) NOT NULL,
        IsActive     bit NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1),
        CONSTRAINT PK_Users PRIMARY KEY (UserId),
        CONSTRAINT UQ_Users_Email UNIQUE (Email),
        -- Supports role-specific profile FKs below.
        CONSTRAINT UQ_Users_Id_Role UNIQUE (UserId, Role),
        CONSTRAINT CK_Users_Role CHECK (Role IN ('Patient','Doctor','Admin')),
        CONSTRAINT CK_Users_FullName CHECK (LEN(LTRIM(RTRIM(FullName))) > 0),
        CONSTRAINT CK_Users_Email CHECK (LEN(LTRIM(RTRIM(Email))) > 0),
        CONSTRAINT CK_Users_PasswordHash CHECK (LEN(PasswordHash) > 0)
    );

    CREATE TABLE dbo.Specialties (
        SpecialtyId int IDENTITY(1,1) NOT NULL,
        Name         nvarchar(100) COLLATE Latin1_General_100_CI_AS NOT NULL,
        CONSTRAINT PK_Specialties PRIMARY KEY (SpecialtyId),
        CONSTRAINT UQ_Specialties_Name UNIQUE (Name),
        CONSTRAINT CK_Specialties_Name CHECK (LEN(LTRIM(RTRIM(Name))) > 0)
    );

    CREATE TABLE dbo.Patients (
        PatientId int IDENTITY(1,1) NOT NULL,
        UserId    int NOT NULL,
        -- Technical role discriminator: prevents a Doctor/Admin user
        -- from being assigned a Patient profile.
        UserRole  varchar(7) NOT NULL CONSTRAINT DF_Patients_UserRole DEFAULT ('Patient'),
        CONSTRAINT PK_Patients PRIMARY KEY (PatientId),
        CONSTRAINT UQ_Patients_UserId UNIQUE (UserId),
        CONSTRAINT CK_Patients_UserRole CHECK (UserRole = 'Patient'),
        CONSTRAINT FK_Patients_Users FOREIGN KEY (UserId, UserRole)
            REFERENCES dbo.Users (UserId, Role)
    );

    CREATE TABLE dbo.Doctors (
        DoctorId    int IDENTITY(1,1) NOT NULL,
        UserId      int NOT NULL,
        UserRole    varchar(7) NOT NULL CONSTRAINT DF_Doctors_UserRole DEFAULT ('Doctor'),
        SpecialtyId int NOT NULL,
        CONSTRAINT PK_Doctors PRIMARY KEY (DoctorId),
        CONSTRAINT UQ_Doctors_UserId UNIQUE (UserId),
        CONSTRAINT CK_Doctors_UserRole CHECK (UserRole = 'Doctor'),
        CONSTRAINT FK_Doctors_Users FOREIGN KEY (UserId, UserRole)
            REFERENCES dbo.Users (UserId, Role),
        CONSTRAINT FK_Doctors_Specialties FOREIGN KEY (SpecialtyId)
            REFERENCES dbo.Specialties (SpecialtyId)
    );

    CREATE TABLE dbo.AvailableSlots (
        SlotId    int IDENTITY(1,1) NOT NULL,
        DoctorId  int NOT NULL,
        SlotDate  date NOT NULL,
        SlotTime  time(0) NOT NULL,
        CONSTRAINT PK_AvailableSlots PRIMARY KEY (SlotId),
        CONSTRAINT FK_AvailableSlots_Doctors FOREIGN KEY (DoctorId)
            REFERENCES dbo.Doctors (DoctorId),
        CONSTRAINT UQ_AvailableSlots_Doctor_Date_Time UNIQUE (DoctorId, SlotDate, SlotTime),
        CONSTRAINT CK_AvailableSlots_MinutePrecision CHECK (DATEPART(second, SlotTime) = 0)
    );

    CREATE TABLE dbo.Appointments (
        AppointmentId int IDENTITY(1001,1) NOT NULL,
        PatientId     int NOT NULL,
        SlotId        int NOT NULL,
        Status        varchar(9) NOT NULL CONSTRAINT DF_Appointments_Status DEFAULT ('Confirmed'),
        Attendance    varchar(8) NOT NULL CONSTRAINT DF_Appointments_Attendance DEFAULT ('Pending'),
        CONSTRAINT PK_Appointments PRIMARY KEY (AppointmentId),
        CONSTRAINT FK_Appointments_Patients FOREIGN KEY (PatientId)
            REFERENCES dbo.Patients (PatientId),
        CONSTRAINT FK_Appointments_AvailableSlots FOREIGN KEY (SlotId)
            REFERENCES dbo.AvailableSlots (SlotId),
        CONSTRAINT CK_Appointments_Status CHECK (Status IN ('Confirmed','Completed','Cancelled')),
        CONSTRAINT CK_Appointments_Attendance CHECK ((Status = 'Completed' AND Attendance IN ('Attended','No-show')) OR (Status <> 'Completed' AND Attendance = 'Pending'))
    );

    CREATE TABLE dbo.AppointmentHistory (
        HistoryId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_AppointmentHistory PRIMARY KEY,
        AppointmentId int NOT NULL,
        ActorUserId int NOT NULL,
        EventType varchar(11) NOT NULL,
        FromSlotId int NULL,
        ToSlotId int NOT NULL,
        OccurredAt datetime2 NOT NULL CONSTRAINT DF_History_OccurredAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_History_Appointment FOREIGN KEY (AppointmentId) REFERENCES dbo.Appointments(AppointmentId),
        CONSTRAINT FK_History_Actor FOREIGN KEY (ActorUserId) REFERENCES dbo.Users(UserId),
        CONSTRAINT FK_History_FromSlot FOREIGN KEY (FromSlotId) REFERENCES dbo.AvailableSlots(SlotId),
        CONSTRAINT FK_History_ToSlot FOREIGN KEY (ToSlotId) REFERENCES dbo.AvailableSlots(SlotId),
        CONSTRAINT CK_History_Event CHECK (
          (EventType IN ('Booked','Imported') AND FromSlotId IS NULL)
          OR (EventType = 'Rescheduled' AND FromSlotId IS NOT NULL AND FromSlotId <> ToSlotId)
          OR (EventType IN ('Completed','Cancelled') AND FromSlotId IS NOT NULL AND FromSlotId = ToSlotId))
    );
    CREATE INDEX IX_History_Appointment ON dbo.AppointmentHistory(AppointmentId, OccurredAt);

    /*
      Critical rule: a slot may have many historical cancelled appointments
      but at most ONE non-cancelled appointment (Confirmed OR Completed).
      A cancellation removes its entry from this unique filtered index;
      a new booking may then use the same slot if it is still in the future.

      The database, not a UI availability check, arbitrates concurrent
      inserts for the same SlotId. Handle duplicate-key errors in the
      proposed booking service and return "slot no longer available".
    */
    CREATE UNIQUE INDEX UX_Appointments_OneNonCancelledPerSlot
        ON dbo.Appointments (SlotId)
        WHERE Status <> 'Cancelled';

    -- Lookup indexes for the proposed doctor list and appointment history.
    CREATE INDEX IX_Doctors_SpecialtyId ON dbo.Doctors (SpecialtyId);
    CREATE INDEX IX_Appointments_PatientId_Status ON dbo.Appointments (PatientId, Status);
    CREATE INDEX IX_Appointments_SlotId ON dbo.Appointments (SlotId);

    -- The four specialties already displayed in the existing UI.
    INSERT INTO dbo.Specialties (Name)
    VALUES (N'General Medicine'), (N'Cardiology'), (N'Dermatology'), (N'Pediatrics');

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

/*
  Design notes
  - Appointment reference is derived as 'CF-' + AppointmentId (e.g. CF-1001).
  - Doctor and appointment date/time are derived by joining AvailableSlots.
  - Doctor display name and active status are derived by joining Users.
  - No IsBooked column: availability is derived from the appointment state.
  - Foreign keys default to NO ACTION: historical references are preserved.
  - No dynamic GETDATE() CHECK: validate future times in the booking service.
  - Account creation must insert the User and its matching profile together.
  - PasswordHash is for the intended secure system only, never plaintext.
  - Enforce role, ownership, same-doctor future reschedule and elapsed-slot attendance in the future service.
  - Update booking and insert its history event in one transaction; rescheduling changes SlotId without changing AppointmentId.
  - Schedule batch insertion is all-or-nothing; specialty rename retains SpecialtyId.
  - Historical slot FKs prevent deletion even after rescheduling.
*/
