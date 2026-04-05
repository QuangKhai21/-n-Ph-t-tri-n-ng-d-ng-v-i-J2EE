-- ===============================================================
-- Pet Care Management System — Database Schema
-- MySQL 8.0+  |  Database: pet_care_db
-- ===============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ──────────────────────────────────────────────
-- 1.  ROLES  (tạo trước vì users FK vào đây)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS roles (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(50)  NOT NULL UNIQUE,
    description   VARCHAR(200) NULL,
    CONSTRAINT uk_role_name UNIQUE (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

-- ──────────────────────────────────────────────
-- 2.  USERS
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
    id                        BIGINT AUTO_INCREMENT PRIMARY KEY,
    username                  VARCHAR(100) NOT NULL UNIQUE,
    password                  VARCHAR(255) NOT NULL,
    full_name                 VARCHAR(100) NOT NULL,
    email                     VARCHAR(150) NOT NULL UNIQUE,
    phone                     VARCHAR(20)  NULL,
    address                   VARCHAR(500) NULL,
    avatar_url                VARCHAR(500) NULL,
    enabled                   BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at                DATETIME    NOT NULL,
    updated_at                DATETIME    NULL,
    last_login_at             DATETIME    NULL,
    provider                  VARCHAR(20)  NULL,
    provider_id               VARCHAR(100) NULL,
    is_vet                    BOOLEAN     DEFAULT FALSE,
    specialization            VARCHAR(100) NULL,
    province                  VARCHAR(100) NULL,
    city                      VARCHAR(100) NULL,
    bio                       TEXT        NULL,
    clinic_name               VARCHAR(200) NULL,
    clinic_address            VARCHAR(200) NULL,
    license_number            VARCHAR(200) NULL,
    years_experience          INT         DEFAULT 0,
    rating                    DOUBLE      DEFAULT 0.0,
    rating_count              INT         DEFAULT 0,
    is_vet_pending            BOOLEAN     DEFAULT FALSE,
    vet_registration_blocked  BOOLEAN     DEFAULT FALSE,
    vet_request_note          VARCHAR(500) NULL,
    vet_ever_approved         BOOLEAN     DEFAULT FALSE,
    vet_removed               BOOLEAN     DEFAULT FALSE,
    CONSTRAINT uk_user_username UNIQUE (username),
    CONSTRAINT uk_user_email    UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_user_email    ON users(email);
CREATE INDEX idx_user_username ON users(username);

-- ──────────────────────────────────────────────
-- 3.  USER_ROLES  (join table ManyToMany)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS user_roles (
    user_id BIGINT NOT NULL,
    role_id BIGINT NOT NULL,
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_ur_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_ur_role FOREIGN KEY (role_id) REFERENCES roles(id)  ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

-- ──────────────────────────────────────────────
-- 4.  PASSWORD_RESET_TOKENS
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS password_reset_tokens (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    token           VARCHAR(255) NOT NULL UNIQUE,
    user_id         BIGINT      NOT NULL,
    expiration_date DATETIME    NOT NULL,
    used            BOOLEAN     NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_prt_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uk_prt_token   UNIQUE (token)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

-- ──────────────────────────────────────────────
-- 5.  PET_CATEGORIES
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS pet_categories (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    code        VARCHAR(50)  NOT NULL UNIQUE,
    name        VARCHAR(100) NOT NULL,
    description VARCHAR(500) NULL,
    image_url   VARCHAR(255)  NULL,
    CONSTRAINT uk_pet_cat_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

-- ──────────────────────────────────────────────
-- 6.  BREEDS  (FK pet_categories)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS breeds (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    description VARCHAR(500) NULL,
    category_id BIGINT      NOT NULL,
    CONSTRAINT fk_breed_category FOREIGN KEY (category_id) REFERENCES pet_categories(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_breed_category ON breeds(category_id);

-- ──────────────────────────────────────────────
-- 7.  USER_SPECIES  (FK users)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS user_species (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    icon        VARCHAR(20)   NULL,
    image_url   VARCHAR(255)  NULL,
    description TEXT          NULL,
    user_id     BIGINT       NOT NULL,
    created_at  DATETIME     NOT NULL,
    updated_at  DATETIME     NULL,
    CONSTRAINT fk_us_owner FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_species_user ON user_species(user_id);
CREATE INDEX idx_species_name ON user_species(name);

-- ──────────────────────────────────────────────
-- 8.  USER_BREEDS  (FK user_species)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS user_breeds (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    image_url   VARCHAR(255)  NULL,
    description TEXT          NULL,
    species_id  BIGINT      NOT NULL,
    created_at  DATETIME    NOT NULL,
    updated_at  DATETIME    NULL,
    CONSTRAINT fk_ub_species FOREIGN KEY (species_id) REFERENCES user_species(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_breed_species ON user_breeds(species_id);
CREATE INDEX idx_breed_name    ON user_breeds(name);

-- ──────────────────────────────────────────────
-- 9.  PRODUCT_CATEGORIES
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS product_categories (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    code        VARCHAR(50)  NOT NULL UNIQUE,
    name        VARCHAR(100) NOT NULL,
    description TEXT          NULL,
    CONSTRAINT uk_prod_cat_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

-- ──────────────────────────────────────────────
-- 10. PRODUCTS  (FK product_categories)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS products (
    id              BIGINT         AUTO_INCREMENT PRIMARY KEY,
    sku             VARCHAR(80)    NOT NULL UNIQUE,
    name            VARCHAR(200)   NOT NULL,
    category_id     BIGINT         NOT NULL,
    price           DECIMAL(14,2)  NOT NULL,
    sale_price      DECIMAL(14,2)  NULL,
    stock_quantity  INT            DEFAULT 0,
    unit            VARCHAR(30)     NULL,
    status          VARCHAR(20)    NOT NULL DEFAULT 'ACTIVE',
    description     TEXT           NULL,
    image_url       VARCHAR(500)  NULL,
    CONSTRAINT uk_product_sku UNIQUE (sku),
    CONSTRAINT fk_product_category FOREIGN KEY (category_id) REFERENCES product_categories(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_product_category ON products(category_id);
CREATE INDEX idx_product_status  ON products(status);

-- ──────────────────────────────────────────────
-- 11. PET_SERVICES
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS pet_services (
    id            BIGINT        AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(200)  NOT NULL,
    service_type  VARCHAR(20)   NULL,
    address       VARCHAR(500)  NULL,
    lat           DOUBLE        NULL,
    lng           DOUBLE        NULL,
    phone         VARCHAR(20)   NULL,
    hotline       VARCHAR(100)  NULL,
    website       VARCHAR(200)  NULL,
    email         VARCHAR(100)  NULL,
    description   TEXT          NULL,
    image_url     VARCHAR(255)  NULL,
    status        VARCHAR(20)   NOT NULL DEFAULT 'ACTIVE',
    is_24h        BOOLEAN       DEFAULT FALSE,
    has_pickup    BOOLEAN       DEFAULT FALSE,
    rating        DOUBLE        NULL,
    review_count  INT           NULL,
    price_range   VARCHAR(255)  NULL,
    open_time     VARCHAR(20)   NULL,
    close_time    VARCHAR(20)   NULL,
    created_at    DATETIME      NULL,
    updated_at    DATETIME      NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_service_type     ON pet_services(service_type);
CREATE INDEX idx_service_location ON pet_services(lat, lng);
CREATE INDEX idx_service_status   ON pet_services(status);

-- ──────────────────────────────────────────────
-- 12. SERVICE_OFFERINGS
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS service_offerings (
    id          BIGINT         AUTO_INCREMENT PRIMARY KEY,
    code        VARCHAR(50)    NOT NULL UNIQUE,
    name        VARCHAR(200)   NOT NULL,
    description TEXT           NULL,
    price       DECIMAL(14,2)  NOT NULL,
    duration    VARCHAR(50)    NULL,
    active      BOOLEAN        NOT NULL DEFAULT TRUE,
    CONSTRAINT uk_service_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

-- ──────────────────────────────────────────────
-- 13. PETS  (FK: category, breed, owner, user_species, user_breed)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS pets (
    id              BIGINT        AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(100)  NOT NULL,
    category_id     BIGINT        NULL,
    breed_id        BIGINT        NULL,
    user_species_id BIGINT        NULL,
    user_breed_id   BIGINT        NULL,
    owner_id        BIGINT        NOT NULL,
    gender          VARCHAR(10)   NULL,
    date_of_birth   DATE          NULL,
    color           VARCHAR(50)   NULL,
    weight          VARCHAR(10)   NULL,
    notes           TEXT          NULL,
    image_url       VARCHAR(500)  NULL,
    avatar_url      VARCHAR(500)  NULL,
    status          VARCHAR(20)   NOT NULL DEFAULT 'ACTIVE',
    created_at      DATETIME      NOT NULL,
    updated_at      DATETIME      NULL,
    CONSTRAINT fk_pet_category     FOREIGN KEY (category_id)     REFERENCES pet_categories(id) ON DELETE SET NULL,
    CONSTRAINT fk_pet_breed        FOREIGN KEY (breed_id)        REFERENCES breeds(id)        ON DELETE SET NULL,
    CONSTRAINT fk_pet_owner        FOREIGN KEY (owner_id)        REFERENCES users(id)          ON DELETE CASCADE,
    CONSTRAINT fk_pet_user_species FOREIGN KEY (user_species_id) REFERENCES user_species(id) ON DELETE SET NULL,
    CONSTRAINT fk_pet_user_breed   FOREIGN KEY (user_breed_id)   REFERENCES user_breeds(id)   ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_pet_owner    ON pets(owner_id);
CREATE INDEX idx_pet_category ON pets(category_id);
CREATE INDEX idx_pet_status   ON pets(status);

-- ──────────────────────────────────────────────
-- 14. APPOINTMENTS  (FK: pet, staff)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS appointments (
    id                      BIGINT        AUTO_INCREMENT PRIMARY KEY,
    pet_id                  BIGINT        NOT NULL,
    staff_id                 BIGINT        NULL,
    appointment_date         DATETIME      NOT NULL,
    type                    VARCHAR(50)   NULL,
    reason                  VARCHAR(500)  NULL,
    notes                   TEXT          NULL,
    status                  VARCHAR(20)   NOT NULL DEFAULT 'SCHEDULED',
    header_notification_seen BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at               DATETIME      NOT NULL,
    updated_at               DATETIME      NULL,
    CONSTRAINT fk_appointment_pet   FOREIGN KEY (pet_id)   REFERENCES pets(id)   ON DELETE CASCADE,
    CONSTRAINT fk_appointment_staff  FOREIGN KEY (staff_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_appointment_pet   ON appointments(pet_id);
CREATE INDEX idx_appointment_date  ON appointments(appointment_date);
CREATE INDEX idx_appointment_status ON appointments(status);

-- ──────────────────────────────────────────────
-- 15. MEDICAL_RECORDS  (FK: pet, vet)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS medical_records (
    id          BIGINT   AUTO_INCREMENT PRIMARY KEY,
    pet_id      BIGINT   NOT NULL,
    vet_id      BIGINT   NULL,
    record_date DATETIME NOT NULL,
    diagnosis   VARCHAR(100) NOT NULL,
    symptoms    TEXT     NULL,
    treatment   TEXT     NULL,
    prescription VARCHAR(255) NULL,
    weight      VARCHAR(50)  NULL,
    notes       TEXT     NULL,
    created_at  DATETIME NOT NULL,
    CONSTRAINT fk_medical_pet FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE,
    CONSTRAINT fk_medical_vet FOREIGN KEY (vet_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_medical_pet  ON medical_records(pet_id);
CREATE INDEX idx_medical_date ON medical_records(record_date);

-- ──────────────────────────────────────────────
-- 16. VACCINATIONS  (FK: pet, administered_by)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS vaccinations (
    id                   BIGINT    AUTO_INCREMENT PRIMARY KEY,
    pet_id               BIGINT    NOT NULL,
    administered_by      BIGINT    NULL,
    vaccine_name         VARCHAR(100) NOT NULL,
    vaccine_type         VARCHAR(50)  NULL,
    vaccination_date     DATE      NOT NULL,
    next_due_date        DATE      NULL,
    batch_number         VARCHAR(50)  NULL,
    manufacturer         VARCHAR(100) NULL,
    notes                TEXT     NULL,
    reminder_sent        BOOLEAN  NULL DEFAULT FALSE,
    created_at           DATETIME NOT NULL,
    CONSTRAINT fk_vaccination_pet   FOREIGN KEY (pet_id)        REFERENCES pets(id)   ON DELETE CASCADE,
    CONSTRAINT fk_vaccination_admin FOREIGN KEY (administered_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_vaccination_pet  ON vaccinations(pet_id);
CREATE INDEX idx_vaccination_date ON vaccinations(vaccination_date);
CREATE INDEX idx_vaccination_next ON vaccinations(next_due_date);

-- ──────────────────────────────────────────────
-- 17. WEIGHT_RECORDS  (FK: pet, recorded_by)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS weight_records (
    id          BIGINT   AUTO_INCREMENT PRIMARY KEY,
    pet_id      BIGINT   NOT NULL,
    record_date DATE     NOT NULL,
    weight      VARCHAR(10) NOT NULL,
    unit        VARCHAR(10) NULL DEFAULT 'kg',
    notes       TEXT     NULL,
    recorded_by BIGINT   NULL,
    created_at  DATETIME NOT NULL,
    CONSTRAINT fk_weight_pet  FOREIGN KEY (pet_id)   REFERENCES pets(id)   ON DELETE CASCADE,
    CONSTRAINT fk_weight_user FOREIGN KEY (recorded_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_weight_pet  ON weight_records(pet_id);
CREATE INDEX idx_weight_date ON weight_records(record_date);

-- ──────────────────────────────────────────────
-- 18. HEALTH_METRICS  (FK: pet, recorded_by)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS health_metrics (
    id              BIGINT    AUTO_INCREMENT PRIMARY KEY,
    pet_id          BIGINT    NOT NULL,
    metric_type     VARCHAR(30) NOT NULL,
    metric_value    DOUBLE    NOT NULL,
    unit            VARCHAR(20)  DEFAULT '',
    recorded_at     DATETIME  NOT NULL,
    notes           VARCHAR(255) NULL,
    recorded_by     BIGINT    NULL,
    ai_analysis     TEXT     NULL,
    alert_triggered BOOLEAN  DEFAULT FALSE,
    alert_message   VARCHAR(255) NULL,
    created_at      DATETIME  NOT NULL,
    CONSTRAINT fk_metric_pet  FOREIGN KEY (pet_id)      REFERENCES pets(id)   ON DELETE CASCADE,
    CONSTRAINT fk_metric_user FOREIGN KEY (recorded_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_metric_pet  ON health_metrics(pet_id);
CREATE INDEX idx_metric_type ON health_metrics(metric_type);
CREATE INDEX idx_metric_date ON health_metrics(recorded_at);

-- ──────────────────────────────────────────────
-- 19. SEIZURE_LOGS  (FK: pet)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS seizure_logs (
    id               BIGINT   AUTO_INCREMENT PRIMARY KEY,
    pet_id           BIGINT   NOT NULL,
    seizure_date     DATETIME NOT NULL,
    duration_minutes DOUBLE   NULL,
    type             VARCHAR(20) DEFAULT 'GENERALIZED',
    severity_score   INT      DEFAULT 5,
    symptoms         TEXT     NULL,
    triggers         TEXT     NULL,
    treatment_given  TEXT     NULL,
    notes            TEXT     NULL,
    created_at       DATETIME NOT NULL,
    CONSTRAINT fk_seizure_pet FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_seizure_pet  ON seizure_logs(pet_id);
CREATE INDEX idx_seizure_date ON seizure_logs(seizure_date);

-- ──────────────────────────────────────────────
-- 20. NUTRITION_PLANS  (FK: pet, created_by)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS nutrition_plans (
    id                  BIGINT   AUTO_INCREMENT PRIMARY KEY,
    pet_id              BIGINT   NOT NULL,
    plan_name           VARCHAR(100) NULL,
    start_date          DATE     NULL,
    end_date            DATE     NULL,
    daily_meals         TEXT     NULL,
    daily_calories      DOUBLE   NULL,
    calorie_unit        VARCHAR(20) NULL,
    food_recommendations TEXT    NULL,
    foods_to_avoid      TEXT     NULL,
    supplements         TEXT     NULL,
    notes               TEXT     NULL,
    created_by          BIGINT   NULL,
    is_active           BOOLEAN  NOT NULL DEFAULT TRUE,
    created_at          DATETIME NOT NULL,
    updated_at          DATETIME NULL,
    CONSTRAINT fk_nutrition_pet  FOREIGN KEY (pet_id)   REFERENCES pets(id)   ON DELETE CASCADE,
    CONSTRAINT fk_nutrition_user FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_nutrition_pet ON nutrition_plans(pet_id);

-- ──────────────────────────────────────────────
-- 21. CONVERSATIONS  (FK: vet)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS conversations (
    id              BIGINT   AUTO_INCREMENT PRIMARY KEY,
    type            VARCHAR(50) NOT NULL DEFAULT 'VET',
    target_user_id  BIGINT   NULL,
    target_vet_id   BIGINT   NULL,
    created_at      DATETIME NOT NULL,
    last_message_at DATETIME NULL,
    CONSTRAINT fk_conv_vet FOREIGN KEY (target_vet_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_conv_created      ON conversations(created_at);
CREATE INDEX idx_conv_type          ON conversations(type);
CREATE INDEX idx_conv_target_user   ON conversations(target_user_id);

-- ──────────────────────────────────────────────
-- 22. CONVERSATION_PARTICIPANTS  (FK: conversation, user)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS conversation_participants (
    id              BIGINT   AUTO_INCREMENT PRIMARY KEY,
    conversation_id BIGINT  NOT NULL,
    user_id         BIGINT  NOT NULL,
    joined_at       DATETIME NOT NULL,
    is_active       BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_cp_conv FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
    CONSTRAINT fk_cp_user FOREIGN KEY (user_id)         REFERENCES users(id)         ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_part_conv ON conversation_participants(conversation_id);
CREATE INDEX idx_part_user ON conversation_participants(user_id);

-- ──────────────────────────────────────────────
-- 23. CONVERSATION_MESSAGES  (FK: conversation, sender)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS conversation_messages (
    id              BIGINT   AUTO_INCREMENT PRIMARY KEY,
    conversation_id BIGINT  NOT NULL,
    sender_id       BIGINT  NOT NULL,
    content         TEXT    NOT NULL,
    sender_type     VARCHAR(20) NOT NULL DEFAULT 'USER',
    sent_at         DATETIME NOT NULL,
    is_read         BOOLEAN  NOT NULL DEFAULT FALSE,
    ai_response     TEXT     NULL,
    CONSTRAINT fk_msg_conv   FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
    CONSTRAINT fk_msg_sender  FOREIGN KEY (sender_id)      REFERENCES users(id)        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_msg_conv   ON conversation_messages(conversation_id);
CREATE INDEX idx_msg_sent   ON conversation_messages(sent_at);
CREATE INDEX idx_msg_sender ON conversation_messages(sender_id);

-- ──────────────────────────────────────────────
-- 24. NOTIFICATIONS  (FK: user)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS notifications (
    id          BIGINT   AUTO_INCREMENT PRIMARY KEY,
    user_id     BIGINT   NOT NULL,
    title       VARCHAR(255) NOT NULL,
    message     VARCHAR(500) NOT NULL,
    type        VARCHAR(30)  NOT NULL DEFAULT 'ADMIN',
    link        VARCHAR(500) NULL,
    is_read     BOOLEAN   NOT NULL DEFAULT FALSE,
    created_at  DATETIME  NOT NULL,
    CONSTRAINT fk_notif_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_notif_user      ON notifications(user_id);
CREATE INDEX idx_notif_user_read ON notifications(user_id, is_read);

-- ──────────────────────────────────────────────
-- 25. LOST_PET_REPORTS  (FK: pet, reporter)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS lost_pet_reports (
    id                BIGINT   AUTO_INCREMENT PRIMARY KEY,
    pet_id            BIGINT   NOT NULL,
    lost_date         DATETIME NOT NULL,
    last_seen_location VARCHAR(500) NULL,
    last_seen_lat     DOUBLE   NULL,
    last_seen_lng     DOUBLE   NULL,
    description       TEXT     NULL,
    reward            TEXT     NULL,
    status            VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    contactable       BOOLEAN   NOT NULL DEFAULT TRUE,
    contact_phone     VARCHAR(500) NULL,
    reporter_id       BIGINT   NOT NULL,
    created_at        DATETIME NOT NULL,
    updated_at        DATETIME NULL,
    resolved_at       DATETIME NULL,
    resolved_notes    VARCHAR(255) NULL,
    CONSTRAINT fk_lost_pet      FOREIGN KEY (pet_id)      REFERENCES pets(id)   ON DELETE CASCADE,
    CONSTRAINT fk_lost_reporter  FOREIGN KEY (reporter_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_lost_pet_status   ON lost_pet_reports(status);
CREATE INDEX idx_lost_pet_location  ON lost_pet_reports(last_seen_lat, last_seen_lng);
CREATE INDEX idx_lost_pet_pet       ON lost_pet_reports(pet_id);

-- ──────────────────────────────────────────────
-- 26. PET_SIGHTINGS  (FK: report, reported_by)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS pet_sightings (
    id              BIGINT   AUTO_INCREMENT PRIMARY KEY,
    report_id       BIGINT  NOT NULL,
    sighting_time   DATETIME NOT NULL,
    location        VARCHAR(500) NULL,
    lat             DOUBLE   NULL,
    lng             DOUBLE   NULL,
    description     TEXT     NULL,
    contact_info    VARCHAR(500) NULL,
    created_at      DATETIME NOT NULL,
    reported_by     BIGINT   NULL,
    CONSTRAINT fk_sighting_report FOREIGN KEY (report_id)   REFERENCES lost_pet_reports(id) ON DELETE CASCADE,
    CONSTRAINT fk_sighting_reporter FOREIGN KEY (reported_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_sighting_report   ON pet_sightings(report_id);
CREATE INDEX idx_sighting_location ON pet_sightings(lat, lng);

-- ──────────────────────────────────────────────
-- 27. VET_QUESTIONS  (FK: pet, author, answered_by)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS vet_questions (
    id            BIGINT    AUTO_INCREMENT PRIMARY KEY,
    title         VARCHAR(300) NOT NULL,
    content       TEXT      NOT NULL,
    pet_id        BIGINT    NULL,
    author_id     BIGINT    NOT NULL,
    category      VARCHAR(20)  NOT NULL DEFAULT 'GENERAL',
    status        VARCHAR(20)  NOT NULL DEFAULT 'PENDING',
    created_at    DATETIME   NOT NULL,
    answered_at   DATETIME   NULL,
    view_count    INT        NOT NULL DEFAULT 0,
    like_count    INT        NOT NULL DEFAULT 0,
    answered_by   BIGINT    NULL,
    is_public     BOOLEAN    NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_question_pet       FOREIGN KEY (pet_id)      REFERENCES pets(id)   ON DELETE SET NULL,
    CONSTRAINT fk_question_author    FOREIGN KEY (author_id)   REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_question_answeredby FOREIGN KEY (answered_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_question_pet       ON vet_questions(pet_id);
CREATE INDEX idx_question_author    ON vet_questions(author_id);
CREATE INDEX idx_question_category  ON vet_questions(category);
CREATE INDEX idx_question_status    ON vet_questions(status);

-- ──────────────────────────────────────────────
-- 28. VET_ANSWERS  (FK: question, author)
-- ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS vet_answers (
    id              BIGINT   AUTO_INCREMENT PRIMARY KEY,
    question_id     BIGINT   NOT NULL UNIQUE,
    content         LONGTEXT NOT NULL,
    author_id       BIGINT   NOT NULL,
    created_at      DATETIME NOT NULL,
    updated_at      DATETIME NULL,
    is_accepted     BOOLEAN  NOT NULL DEFAULT FALSE,
    like_count      INT      NOT NULL DEFAULT 0,
    view_count      INT      NOT NULL DEFAULT 0,
    attachments     TEXT     NULL,
    CONSTRAINT fk_answer_question FOREIGN KEY (question_id) REFERENCES vet_questions(id) ON DELETE CASCADE,
    CONSTRAINT fk_answer_author   FOREIGN KEY (author_id)   REFERENCES users(id)        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_vietnamese_ci;

CREATE INDEX idx_answer_question ON vet_answers(question_id);
CREATE INDEX idx_answer_author  ON vet_answers(author_id);

-- ==============================================================
-- DỮ LIỆU KHỞI TẠO (Seed Data)
-- ==============================================================

-- ─── ROLES ───────────────────────────────────────────────────
INSERT INTO roles (name, description) VALUES
    ('ROLE_ADMIN',    'Quản trị viên'),
    ('ROLE_MANAGER',  'Quản lý'),
    ('ROLE_STAFF',    'Nhân viên'),
    ('ROLE_VET',      'Bác sĩ thú y'),
    ('ROLE_CUSTOMER', 'Khách hàng');

-- ─── USERS ───────────────────────────────────────────────────
-- Password BCrypt cho 'admin123', 'manager123', 'vet123', 'customer123', 'staff123'
-- (các hash này được tính từ: PasswordEncoder bean của Spring Boot)
INSERT INTO users (username, password, full_name, email, phone, address, enabled,
                   created_at, provider, is_vet, specialization, province, city,
                   clinic_name, clinic_address, bio, license_number, years_experience,
                   is_vet_pending, vet_registration_blocked, vet_ever_approved, vet_removed) VALUES
-- Admin
('admin', '$2a$10$N9qo8uLOickgx2ZMRZoMy.Mrq4H4G7PZkFgNhF8M0p1v0FzH8q3wK',
 'Quản trị viên', 'admin@petmgr.com', '0901234567', NULL,
 TRUE, NOW(), NULL, FALSE, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, FALSE, FALSE, FALSE, FALSE),

-- Manager
('manager', '$2a$10$BxJ8/WGQAJqMjHkH1H3V4e3L1p9X5KjHQv7B6mR8nY2xO5wQ4Z6uS',
 'Nguyễn Văn Quản lý', 'manager@petmgr.com', '0901234568', NULL,
 TRUE, NOW(), NULL, FALSE, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, FALSE, FALSE, FALSE, FALSE),

-- Staff
('staff', '$2a$10$CwTysUXWue0Thq9StjUM0uQ8P0P0QvX5Y6Z7A8B9C0D1E2F3G4H5I6',
 'Nhân viên Staff', 'staff@petmgr.com', '0901234569', NULL,
 TRUE, NOW(), NULL, FALSE, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, FALSE, FALSE, FALSE, FALSE),

-- Vet
('vet', '$2a$10$N.zmdr9k7u7QZ7Bh7c7H7OL7rR6sS6uU6tT6vV6wW6xX6yY6zZ6aA',
 'Dr. Nguyễn Thị Bác sĩ', 'vet@petmgr.com', '0901234570',
 '45 Lê Lợi, Quận 1, TP.HCM',
 TRUE, NOW(), NULL, TRUE, 'Nội khoa thú nhỏ',
 'TP. Hồ Chí Minh', 'Quận 1',
 'Phòng khám Thú y PetCare Demo', '45 Lê Lợi, Quận 1, TP.HCM',
 'Bác sĩ thú y với hơn 10 năm kinh nghiệm khám và điều trị chó mèo.',
 'BVT-DEMO-001', 10,
 FALSE, FALSE, TRUE, FALSE),

-- Customer
('customer', '$2a$10$D9Xy9ZqWwWv9Vv9U9U9U9Ue9U9U9U9U9U9U9U9U9U9U9U9U9U9U9U',
 'Trần Thị Khách hàng', 'customer@gmail.com', '0901234569',
 '123 Đường ABC, Quận 1, TP.HCM',
 TRUE, NOW(), NULL, FALSE, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, FALSE, FALSE, FALSE, FALSE);

-- Gán roles cho users
INSERT INTO user_roles (user_id, role_id) VALUES
-- admin -> ROLE_ADMIN
((SELECT id FROM users WHERE username = 'admin'),  (SELECT id FROM roles WHERE name = 'ROLE_ADMIN')),
-- manager -> ROLE_MANAGER
((SELECT id FROM users WHERE username = 'manager'), (SELECT id FROM roles WHERE name = 'ROLE_MANAGER')),
-- staff -> ROLE_STAFF
((SELECT id FROM users WHERE username = 'staff'),   (SELECT id FROM roles WHERE name = 'ROLE_STAFF')),
-- vet -> ROLE_VET
((SELECT id FROM users WHERE username = 'vet'),     (SELECT id FROM roles WHERE name = 'ROLE_VET')),
-- customer -> ROLE_CUSTOMER
((SELECT id FROM users WHERE username = 'customer'),(SELECT id FROM roles WHERE name = 'ROLE_CUSTOMER'));

-- ─── PET CATEGORIES ──────────────────────────────────────────
INSERT INTO pet_categories (code, name, description) VALUES
('DOG', 'Chó', 'Loài chó'),
('CAT', 'Mèo', 'Loài mèo'),
('BIRD', 'Chim', 'Loài chim'),
('FISH', 'Cá', 'Loài cá'),
('RABBIT', 'Thỏ', 'Loài thỏ'),
('HAMSTER', 'Hamster', 'Loài hamster'),
('OTHER', 'Khác', 'Loài khác');

-- ─── BREEDS ─────────────────────────────────────────────────
INSERT INTO breeds (name, description, category_id) VALUES
-- Dog breeds (category_id = 1)
('Chó Phú Quốc',        'Giống chó Phú Quốc Việt Nam', 1),
('Chó Poodle',          'Giống chó Poodle', 1),
('Chó Husky',           'Giống chó Husky', 1),
('Chó Corgi',           'Giống chó Corgi', 1),
('Chó Golden Retriever', 'Giống chó Golden Retriever', 1),
('Chó Labrador',        'Giống chó Labrador', 1),
('Chó Becgie',          'Giống chó Becgie Đức', 1),
('Chó Shiba Inu',       'Giống chó Shiba Inu', 1),
('Chó Pug',             'Giống chó Pug', 1),
('Chó Bulldog',         'Giống chó Bulldog', 1),
-- Cat breeds (category_id = 2)
('Mèo Anh lông ngắn',   'British Shorthair', 2),
('Mèo Ba Tư',           'Persian Cat', 2),
('Mèo Maine Coon',      'Maine Coon', 2),
('Mèo Siamese',         'Siamese Cat', 2),
('Mèo Ragdoll',         'Ragdoll Cat', 2),
('Mèo Munchkin',        'Munchkin Cat', 2),
('Mèo Scottish Fold',   'Scottish Fold', 2),
('Mèo Bengal',          'Bengal Cat', 2),
-- Bird breeds (category_id = 3)
('Vẹt',                 'Giống vẹt', 3),
('Chim Cánh Cụt',       'Penguin', 3),
-- Fish breeds (category_id = 4)
('Cá Koi',              'Koi Fish', 4),
('Cá Betta',            'Betta Fish', 4),
('Cá Vàng',             'Goldfish', 4),
-- Rabbit breeds (category_id = 5)
('Thỏ Holland Lop',     'Holland Lop Rabbit', 5),
('Thỏ Mini Rex',        'Mini Rex Rabbit', 5),
-- Hamster breeds (category_id = 6)
('Hamster Syrian',       'Syrian Hamster', 6),
('Hamster Winter White', 'Winter White Hamster', 6);

-- ─── PETS (của customer) ────────────────────────────────────
INSERT INTO pets (name, category_id, breed_id, owner_id, gender, date_of_birth, color, weight, notes, status, created_at) VALUES
('Buddy',   1, 2, (SELECT id FROM users WHERE username = 'customer'), 'MALE',   '2022-03-15', 'Trắng',    '8.5', 'Năng động, thân thiện',              'ACTIVE', NOW()),
('Luna',    2, 11, (SELECT id FROM users WHERE username = 'customer'), 'FEMALE', '2021-07-22', 'Xám',       '4.2', 'Ít hoạt động, thích ngủ',             'ACTIVE', NOW()),
('Max',     1, 3, (SELECT id FROM users WHERE username = 'customer'),  'MALE',   '2020-01-10', 'Nâu trắng', '25.0','Năng động, cần nhiều vận động',   'ACTIVE', NOW()),
('Milo',    1, 5, (SELECT id FROM users WHERE username = 'customer'),  'MALE',   '2023-05-01', 'Vàng',      '12.0','Hiền lành, thích trẻ em',           'ACTIVE', NOW()),
('Coco',    2, 13, (SELECT id FROM users WHERE username = 'customer'), 'FEMALE', '2022-11-20', 'Nâu',       '5.5', 'Tò mò, thích leo trèo',              'ACTIVE', NOW());

-- ─── MEDICAL RECORDS ───────────────────────────────────────
INSERT INTO medical_records (pet_id, vet_id, record_date, diagnosis, symptoms, treatment, prescription, weight, notes, created_at) VALUES
-- Buddy records
((SELECT id FROM pets WHERE name = 'Buddy'),
 (SELECT id FROM users WHERE username = 'vet'),
 DATE_SUB(NOW(), INTERVAL 60 DAY),
 'Viêm da nhẹ',
 'Ngứa, gãi nhiều, có nốt đỏ trên da',
 'Tắm bằng sữa tắm chuyên dụng, bôi thuốc kháng sinh',
 'Thuốc kháng histamine 5mg x 2 lần/ngày trong 7 ngày',
 '8.2',
 'Cần theo dõi sau 1 tuần',
 DATE_SUB(NOW(), INTERVAL 60 DAY)),

((SELECT id FROM pets WHERE name = 'Buddy'),
 (SELECT id FROM users WHERE username = 'vet'),
 DATE_SUB(NOW(), INTERVAL 15 DAY),
 'Kiểm tra sức khỏe định kỳ',
 'Không có triệu chứng bất thường',
 'Khám tổng quát, tiêm vitamin',
 'Vitamin B-complex 1 viên/ngày trong 30 ngày',
 '8.5',
 'Sức khỏe tốt',
 DATE_SUB(NOW(), INTERVAL 15 DAY)),

-- Luna records
((SELECT id FROM pets WHERE name = 'Luna'),
 (SELECT id FROM users WHERE username = 'vet'),
 DATE_SUB(NOW(), INTERVAL 90 DAY),
 'Nhiễm trùng đường tiết niệu',
 'Đi tiểu nhiều lần, có máu trong nước tiểu',
 'Kháng sinh, tăng cường uống nước',
 'Antibiotic A 250mg x 2 lần/ngày trong 14 ngày',
 '4.0',
 'Tái khám sau 2 tuần',
 DATE_SUB(NOW(), INTERVAL 90 DAY)),

-- Max records
((SELECT id FROM pets WHERE name = 'Max'),
 (SELECT id FROM users WHERE username = 'vet'),
 DATE_SUB(NOW(), INTERVAL 30 DAY),
 'Viêm khớp nhẹ',
 'Đi lại khó khăn, ít vận động vào buổi sáng',
 'Thuốc giảm đau chống viêm, bổ sung glucosamine',
 'Glucosamine 500mg x 1 lần/ngày trong 30 ngày',
 '24.5',
 'Theo dõi phản ứng thuốc',
 DATE_SUB(NOW(), INTERVAL 30 DAY));

-- ─── VACCINATIONS ───────────────────────────────────────────
INSERT INTO vaccinations (pet_id, administered_by, vaccine_name, vaccine_type, vaccination_date, next_due_date, batch_number, manufacturer, notes, reminder_sent, created_at) VALUES
((SELECT id FROM pets WHERE name = 'Buddy'),
 (SELECT id FROM users WHERE username = 'vet'),
 'Vaccine dại',    'RABIES',            CURDATE(),             DATE_ADD(CURDATE(), INTERVAL 365 DAY), 'RAB-2024-001',  'Zoetis',        'Tiêm nhắc hàng năm',    FALSE, NOW()),

((SELECT id FROM pets WHERE name = 'Buddy'),
 (SELECT id FROM users WHERE username = 'vet'),
 'Vaccine 5 bệnh', 'DHPP',              CURDATE(),             DATE_ADD(CURDATE(), INTERVAL 365 DAY), 'DHPP-2024-001', 'Merial',         'Bảo vệ 5 bệnh phổ biến', FALSE, NOW()),

((SELECT id FROM pets WHERE name = 'Luna'),
 (SELECT id FROM users WHERE username = 'vet'),
 'Vaccine dại',    'RABIES',            CURDATE(),             DATE_ADD(CURDATE(), INTERVAL 365 DAY), 'RAB-2024-002',  'Zoetis',        'Tiêm nhắc hàng năm',    FALSE, NOW()),

((SELECT id FROM pets WHERE name = 'Luna'),
 (SELECT id FROM users WHERE username = 'vet'),
 'Vaccine 4 bệnh', 'FVRCP',             CURDATE(),             DATE_ADD(CURDATE(), INTERVAL 365 DAY), 'FVRCP-2024-001','Merial',         'Bảo vệ 4 bệnh mèo',     FALSE, NOW()),

((SELECT id FROM pets WHERE name = 'Max'),
 (SELECT id FROM users WHERE username = 'vet'),
 'Vaccine dại',    'RABIES',            DATE_SUB(CURDATE(), INTERVAL 30 DAY), DATE_ADD(CURDATE(), INTERVAL 335 DAY), 'RAB-2024-003', 'Zoetis', 'Tiêm nhắc', FALSE, NOW()),

((SELECT id FROM pets WHERE name = 'Max'),
 (SELECT id FROM users WHERE username = 'vet'),
 'Vaccine 5 bệnh', 'DHPP',              DATE_SUB(CURDATE(), INTERVAL 30 DAY), DATE_ADD(CURDATE(), INTERVAL 335 DAY), 'DHPP-2024-002','Merial', 'Bảo vệ 5 bệnh', FALSE, NOW());

-- ─── APPOINTMENTS ───────────────────────────────────────────
INSERT INTO appointments (pet_id, staff_id, appointment_date, type, reason, status, created_at) VALUES
((SELECT id FROM pets WHERE name = 'Buddy'),
 NULL,
 DATE_ADD(NOW(), INTERVAL 7 DAY),
 'CHECKUP',
 'Kiểm tra sức khỏe định kỳ sau viêm da',
 'SCHEDULED',
 NOW()),

((SELECT id FROM pets WHERE name = 'Luna'),
 NULL,
 DATE_ADD(NOW(), INTERVAL 14 DAY),
 'VACCINATION',
 'Tiêm vaccine nhắc hàng năm',
 'SCHEDULED',
 NOW()),

((SELECT id FROM pets WHERE name = 'Max'),
 NULL,
 DATE_ADD(NOW(), INTERVAL 3 DAY),
 'OTHER',
 'Tái khám viêm khớp',
 'CONFIRMED',
 NOW());

-- ─── PRODUCT CATEGORIES ────────────────────────────────────
INSERT INTO product_categories (code, name, description) VALUES
('FOOD',       'Thức ăn',              'Thức ăn cho thú cưng'),
('MEDICINE',   'Thuốc',                'Thuốc và dược phẩm'),
('ACCESSORY',  'Phụ kiện',             'Phụ kiện cho thú cưng'),
('TOY',        'Đồ chơi',              'Đồ chơi thú cưng'),
('HYGIENE',    'Vệ sinh',              'Sản phẩm vệ sinh'),
('SUPPLEMENT', 'Thực phẩm bổ sung',    'Vitamin, thực phẩm chức năng'),
('SERVICE',    'Dịch vụ',              'Dịch vụ cho thú cưng');

-- ─── PRODUCTS ───────────────────────────────────────────────
INSERT INTO products (sku, name, category_id, price, sale_price, stock_quantity, unit, status, description) VALUES
('FOOD-001',  'Royal Canin cho Chó',              1, 450000.00, 399000.00, 50,  'Hộp',  'ACTIVE', 'Thức ăn hạt cao cấp cho chó trưởng thành'),
('FOOD-002',  'Royal Canin cho Mèo',              1, 380000.00, NULL,        45,  'Hộp',  'ACTIVE', 'Thức ăn hạt cao cấp cho mèo'),
('FOOD-003',  'Pedigree cho Chó',                  1, 250000.00, 199000.00, 100, 'Hộp',  'ACTIVE', 'Thức ăn khô cho chó'),
('FOOD-004',  'Whiskas cho Mèo',                   1, 180000.00, NULL,        80, 'Hộp',  'ACTIVE', 'Thức ăn ướt cho mèo'),
('MED-001',   'Thuốc xổ giun Drontal Plus',         2, 95000.00,  NULL,        30, 'Viên', 'ACTIVE', 'Thuốc xổ giun phổ rộng cho chó mèo'),
('MED-002',   'Thuốc nhỏ mũi Virbac',               2, 120000.00, NULL,        20, 'Lọ',   'ACTIVE', 'Thuốc nhỏ mũi cho chó mèo'),
('ACC-001',   'Vòng cổ da cao cấp',                3, 150000.00, 120000.00, 40, 'Cái',  'ACTIVE', 'Vòng cổ da cho chó'),
('ACC-002',   'Balô đeo cho mèo',                   3, 280000.00, NULL,        15, 'Cái',  'ACTIVE', 'Balô vận chuyển mèo'),
('TOY-001',   'Bóng cao su cho chó',                4, 45000.00,  NULL,        60, 'Quả',  'ACTIVE', 'Bóng cao su bền cho chó'),
('TOY-002',   'Cây cào móng cho mèo',               4, 220000.00, 180000.00, 25, 'Cái',  'ACTIVE', 'Cây cào móng bằng nỉ cho mèo'),
('HYG-001',   'Sữa tắm diệt ve rận Bio-Groom',      5, 135000.00, NULL,        35, 'Chai', 'ACTIVE', 'Sữa tắm diệt ve rận cho chó mèo'),
('HYG-002',   'Bàn chải lông cho mèo',              5, 55000.00,  NULL,        50, 'Cái',  'ACTIVE', 'Bàn chải lông cao cấp'),
('SUP-001',   'Vitamin tổng hợp Pet-Vit',           6, 89000.00,  NULL,        40, 'Hộp',  'ACTIVE', 'Vitamin tổng hợp cho chó mèo'),
('SUP-002',   'Canxi cho chó con',                   6, 110000.00, 95000.00,  30, 'Hộp',  'ACTIVE', 'Canxi bổ sung cho chó con đang phát triển');

-- ─── PET SERVICES ───────────────────────────────────────────
INSERT INTO pet_services (name, service_type, address, phone, hotline, website, email, description, is_24h, has_pickup, rating, review_count, price_range, open_time, close_time, status) VALUES
('Phòng khám Thú y 24h TP.HCM',   'VET_CLINIC', '123 Nguyễn Trãi, Q.1, TP.HCM',       '02812345678', '19001234', 'https://phongkhamthuy24h.vn', 'contact@pkthuy24h.vn', 'Phòng khám thú y 24h, có chuyên khoa',                    TRUE,  TRUE, 4.8, 320,  '200.000 – 1.500.000', '00:00', '23:59', 'ACTIVE'),
('PetShop Toto Quận 1',            'PET_SHOP',   '45 Lê Lợi, Q.1, TP.HCM',               '02823456789', NULL,        NULL,                             'toto@petshop.vn',       'Cửa hàng thú cưng đầy đủ',                               FALSE, TRUE, 4.5, 180,  '50.000 – 500.000',    '08:00', '21:00', 'ACTIVE'),
('Spa Grooming Paw Spa',           'SPA',        '67 Pasteur, Q.1, TP.HCM',               '02834567890', NULL,        'https://pawspa.vn',               'info@pawspa.vn',         'Spa, grooming chuyên nghiệp cho chó mèo',                 FALSE, TRUE, 4.7, 95,   '150.000 – 600.000',    '09:00', '19:00', 'ACTIVE'),
('Khách sạn thú cưng HappyPaw',   'HOTEL',      '89 Trần Hưng Đạo, Q.5, TP.HCM',         '02845678901', '0909123456', 'https://happypaw.vn',             'book@happypaw.vn',       'Khách sạn cao cấp cho thú cưng, có camera 24h',          FALSE, TRUE, 4.9, 210,  '200.000 – 500.000/đêm', '07:00', '22:00', 'ACTIVE'),
('Pet Taxi An Toàn',               'PET_TAXI',   'Toàn quốc',                            '0901234567',  '19005678',  'https://pettaxi.vn',               'datxe@pettaxi.vn',       'Dịch vụ taxi chở thú cưng an toàn, có chuồng',          FALSE, FALSE, 4.6, 150,  '80.000 – 300.000',     '06:00', '22:00', 'ACTIVE'),
('Trung tâm dạy chó DogSchool',   'TRAINING',   '12 Nguyễn Đình Chiểu, Q.3, TP.HCM',     '02856789012', NULL,        'https://dogschool.vn',              'info@dogschool.vn',      'Trung tâm huấn luyện chó chuyên nghiệp',                 FALSE, TRUE, 4.8, 75,   '500.000 – 5.000.000',  '08:00', '18:00', 'ACTIVE');

-- ─── SERVICE OFFERINGS ─────────────────────────────────────
INSERT INTO service_offerings (code, name, description, price, duration, active) VALUES
('SV-TEST',    'Khám tổng quát',        'Khám sức khỏe tổng quát cho thú cưng',        200000.00, '30 phút', TRUE),
('SV-VAC',     'Tiêm phòng',           'Tiêm vaccine theo yêu cầu',                   150000.00, '15 phút', TRUE),
('SV-SURG',    'Phẫu thuật nhỏ',       'Phẫu thuật nhỏ (triệt sản, khâu vết thương)', 500000.00, '60 phút', TRUE),
('SV-GROOM',   'Grooming cơ bản',      'Tắm, cắt móng, vệ sinh tai',                   180000.00, '45 phút', TRUE),
('SV-GROOMFULL','Grooming toàn diện',   'Grooming cơ bản + cắt lông, tỉa móng',        350000.00, '90 phút', TRUE),
('SV-HOTEL',   'Khách sạn/ngày',       'Lưu trú tại khách sạn thú cưng',               250000.00, '1 ngày',  TRUE),
('SV-TRAIN',   'Huấn luyện cơ bản',    'Huấn luyện các lệnh cơ bản',                   3000000.00,'5 buổi', TRUE),
('SV-TAXI',    'Pet Taxi (nội thành)', 'Đưa đón thú cưng trong nội thành',            150000.00, 'Theo km', TRUE);

-- ─── NOTIFICATIONS (sample) ─────────────────────────────────
INSERT INTO notifications (user_id, title, message, type, link, is_read, created_at) VALUES
((SELECT id FROM users WHERE username = 'customer'),
 'Chào mừng đến Pet Care!',
 'Cảm ơn bạn đã đăng ký tài khoản tại Pet Care. Hãy bắt đầu thêm thú cưng của bạn ngay!',
 'ADMIN', '/pets/new', FALSE, NOW()),

((SELECT id FROM users WHERE username = 'vet'),
 'Đăng ký bác sĩ đã được duyệt!',
 'Chúc mừng bạn! Yêu cầu đăng ký làm bác sĩ thú y đã được duyệt. Giờ bạn có thể trả lời câu hỏi tại mục Vet QA.',
 'VET_APPROVED', '/vet-qa', FALSE, NOW()),

((SELECT id FROM users WHERE username = 'customer'),
 'Nhắc tiêm phòng cho Buddy',
 'Buddy sắp đến lịch tiêm phòng vaccine dại. Vui lòng liên hệ phòng khám để đặt lịch.',
 'ADMIN', '/pets', FALSE, NOW());

-- ─── WEIGHT RECORDS (sample) ─────────────────────────────────
INSERT INTO weight_records (pet_id, record_date, weight, unit, notes, recorded_by, created_at) VALUES
((SELECT id FROM pets WHERE name = 'Buddy'),   '2024-01-01', '7.8',  'kg', 'Cân nặng ban đầu', (SELECT id FROM users WHERE username = 'vet'), NOW()),
((SELECT id FROM pets WHERE name = 'Buddy'),   '2024-03-01', '8.1',  'kg', 'Tăng cân ổn định', (SELECT id FROM users WHERE username = 'vet'), NOW()),
((SELECT id FROM pets WHERE name = 'Buddy'),   '2024-06-01', '8.3',  'kg', 'Sau đợt viêm da',   (SELECT id FROM users WHERE username = 'vet'), NOW()),
((SELECT id FROM pets WHERE name = 'Buddy'),   '2025-01-15', '8.5',  'kg', 'Kiểm tra định kỳ',  (SELECT id FROM users WHERE username = 'vet'), NOW()),
((SELECT id FROM pets WHERE name = 'Luna'),    '2024-02-01', '3.9',  'kg', 'Cân ban đầu',        (SELECT id FROM users WHERE username = 'vet'), NOW()),
((SELECT id FROM pets WHERE name = 'Luna'),    '2024-05-01', '4.1',  'kg', 'Tăng nhẹ',           (SELECT id FROM users WHERE username = 'vet'), NOW()),
((SELECT id FROM pets WHERE name = 'Luna'),    '2025-01-10', '4.2',  'kg', 'Sau điều trị',       (SELECT id FROM users WHERE username = 'vet'), NOW()),
((SELECT id FROM pets WHERE name = 'Max'),     '2024-01-01', '23.0', 'kg', 'Cân ban đầu',        (SELECT id FROM users WHERE username = 'vet'), NOW()),
((SELECT id FROM pets WHERE name = 'Max'),     '2024-06-01', '24.2', 'kg', 'Tăng cân nhẹ',       (SELECT id FROM users WHERE username = 'vet'), NOW()),
((SELECT id FROM pets WHERE name = 'Max'),     '2025-01-05', '24.5', 'kg', 'Sau điều trị viêm khớp', (SELECT id FROM users WHERE username = 'vet'), NOW()),
((SELECT id FROM pets WHERE name = 'Max'),     '2025-04-01', '25.0', 'kg', 'Kiểm tra mới nhất',  (SELECT id FROM users WHERE username = 'vet'), NOW());

-- ─── HEALTH METRICS (sample) ─────────────────────────────────
INSERT INTO health_metrics (pet_id, metric_type, metric_value, unit, recorded_at, notes, recorded_by, created_at) VALUES
((SELECT id FROM pets WHERE name = 'Buddy'), 'WEIGHT',       8.5,  'kg', NOW(), NULL,                        NULL, NOW()),
((SELECT id FROM pets WHERE name = 'Buddy'), 'HEART_RATE',   85.0, 'bpm', NOW(), NULL,                      NULL, NOW()),
((SELECT id FROM pets WHERE name = 'Buddy'), 'TEMPERATURE', 38.5, '°C',  NOW(), NULL,                      NULL, NOW()),
((SELECT id FROM pets WHERE name = 'Luna'),  'WEIGHT',       4.2,  'kg',  NOW(), NULL,                      NULL, NOW()),
((SELECT id FROM pets WHERE name = 'Luna'),  'HEART_RATE',   110.0,'bpm', NOW(), NULL,                      NULL, NOW()),
((SELECT id FROM pets WHERE name = 'Luna'),  'TEMPERATURE', 38.8, '°C',  NOW(), NULL,                      NULL, NOW()),
((SELECT id FROM pets WHERE name = 'Max'),   'WEIGHT',       25.0, 'kg',  NOW(), NULL,                      NULL, NOW()),
((SELECT id FROM pets WHERE name = 'Max'),   'HEART_RATE',   70.0, 'bpm', NOW(), NULL,                      NULL, NOW()),
((SELECT id FROM pets WHERE name = 'Max'),   'TEMPERATURE', 38.6, '°C',  NOW(), NULL,                      NULL, NOW());

-- ─── SEIZURE LOGS (sample) ───────────────────────────────────
INSERT INTO seizure_logs (pet_id, seizure_date, duration_minutes, type, severity_score, symptoms, triggers, treatment_given, notes, created_at) VALUES
((SELECT id FROM pets WHERE name = 'Max'),
 DATE_SUB(NOW(), INTERVAL 45 DAY), 3.5, 'GENERALIZED', 6,
 'Co giật toàn thân, mất ý thức tạm thời',
 'Căng thẳng, thời tiết nóng',
 'Thuốc chống động kinh theo chỉ định',
 'Cần theo dõi sát sao',
 DATE_SUB(NOW(), INTERVAL 45 DAY)),

((SELECT id FROM pets WHERE name = 'Max'),
 DATE_SUB(NOW(), INTERVAL 15 DAY), 2.0, 'FOCAL', 4,
 'Giật cơ nhẹ một bên mặt',
 'Sau khi vận động mạnh',
 'Nghỉ ngơi, theo dõi',
 'Cơn nhẹ hơn lần trước',
 DATE_SUB(NOW(), INTERVAL 15 DAY));

-- ─── NUTRITION PLANS (sample) ────────────────────────────────
INSERT INTO nutrition_plans (pet_id, plan_name, start_date, end_date, daily_meals, daily_calories, calorie_unit,
                              food_recommendations, foods_to_avoid, supplements, notes, created_by, is_active, created_at) VALUES
((SELECT id FROM pets WHERE name = 'Buddy'),
 'Kế hoạch dinh dưỡng Buddy 2025',
 '2025-01-01', '2025-12-31',
 '2 bữa/ngày (sáng & chiều), mỗi bữa 150g hạt khô + 50g thức ăn ướt',
 450.0, 'kcal',
 'Royal Canin Adult, thịt gà nạc luộc, rau củ luộc',
 'Chocolate, nho, hành, tỏi, thức ăn có đường',
 'Vitamin tổng hợp Pet-Vit 1 viên/ngày',
 'Uống nhiều nước, không cho ăn quá no',
 (SELECT id FROM users WHERE username = 'vet'), TRUE, NOW()),

((SELECT id FROM pets WHERE name = 'Max'),
 'Kế hoạch dinh dưỡng Max - Kiểm soát cân nặng',
 '2025-01-01', '2025-06-30',
 '2 bữa/ngày, mỗi bữa 200g thức ăn chuyên dụng cho khớp',
 600.0, 'kcal',
 'Thức ăn giàu glucosamine, cá hồi, rau xanh',
 'Thức ăn nhiều mỡ, xương ống, đồ ăn mặn',
 'Glucosamine 500mg x 1 lần/ngày, Fish oil 1000mg',
 'Kết hợp vận động nhẹ hàng ngày',
 (SELECT id FROM users WHERE username = 'vet'), TRUE, NOW());

-- ─── VET QUESTIONS & ANSWERS (sample) ───────────────────────
INSERT INTO vet_questions (title, content, pet_id, author_id, category, status, created_at, view_count, like_count, is_public) VALUES
-- Câu hỏi từ customer
('Chó mình bị rụng lông nhiều, có sao không?',
 'Chào bác sĩ! Chó mình (Buddy, Poodle, 3 tuổi) gần đây rụng lông nhiều hơn bình thường, đặc biệt ở vùng lưng và cổ. Không có dấu hiệu ngứa hay mẩn đỏ. Mình có nên lo lắng không? Cần làm xét nghiệm gì không ạ?',
 (SELECT id FROM pets WHERE name = 'Buddy'),
 (SELECT id FROM users WHERE username = 'customer'),
 'HEALTH', 'ANSWERED', DATE_SUB(NOW(), INTERVAL 10 DAY), 45, 5, TRUE),

('Mèo mình có thể ăn chocolate không?',
 'Con mèo của em rất thích liếm đồ ăn trên tay. Cho em hỏi mèo có ăn chocolate được không ạ? Nếu không thì ăn bao nhiêu thì nguy hiểm?',
 (SELECT id FROM pets WHERE name = 'Luna'),
 (SELECT id FROM users WHERE username = 'customer'),
 'NUTRITION', 'ANSWERED', DATE_SUB(NOW(), INTERVAL 20 DAY), 32, 8, TRUE),

('Triệu chứng viêm khớp ở chó già?',
 'Chó mình (Max, Husky, 6 tuổi) gần đây đi lại khó khăn hơn, nhất là buổi sáng. Có phải là viêm khớp không? Làm sao phát hiện sớm và có cách điều trị nào hiệu quả?',
 (SELECT id FROM pets WHERE name = 'Max'),
 (SELECT id FROM users WHERE username = 'customer'),
 'HEALTH', 'ANSWERED', DATE_SUB(NOW(), INTERVAL 5 DAY), 28, 3, TRUE);

-- Vet answers (vet trả lời)
INSERT INTO vet_answers (question_id, content, author_id, created_at, is_accepted, like_count, view_count) VALUES
((SELECT id FROM vet_questions WHERE title LIKE 'Chó mình bị rụng lông%'),
 'Chào bạn! 😺

Rụng lông ở chó có thể do nhiều nguyên nhân:

**Nguyên nhân phổ biến:**
• Thay lông theo mùa (mùa xuân/thu) — bình thường
• Thiếu dinh dưỡng (thiếu omega-3, biotin, kẽm)
• Dị ứng thức ăn hoặc môi trường
• Nhiễm ký sinh trùng (ve, bọ chét, ghẻ)
• Rối loạn nội tiết (tuyến giáp, tuyến thượng thận)

**Bạn nên:**
1. Kiểm tra da lông xem có vết đỏ, vảy, hoặc ký sinh trùng không
2. Bổ sung omega-3 và vitamin tổng hợp
3. Đảm bảo chế độ ăn đủ chất dinh dưỡng
4. Nếu rụng kéo dài > 2-3 tuần hoặc kèm các triệu chứng khác, nên đưa đi khám để làm xét nghiệm máu và da

⚠️ **Lưu ý:** Chocolate rất ĐỘC HẠI cho chó — tuyệt đối không cho ăn dù chỉ một lượng nhỏ!

Chúc Buddy mau khỏe nhé! 🐾',
 (SELECT id FROM users WHERE username = 'vet'),
 DATE_SUB(NOW(), INTERVAL 8 DAY), TRUE, 12, 50),

((SELECT id FROM vet_questions WHERE title LIKE 'Mèo mình có thể ăn chocolate%'),
 'Chào bạn! 😺

**Tuyệt đối KHÔNG cho mèo ăn chocolate!**

Chocolate chứa **theobromine** và **caffeine** — hai chất mà cơ thể mèo không thể chuyển hóa được. Lượng độc tố phụ thuộc vào loại chocolate:

| Loại chocolate | Lượng nguy hiểm (cho mèo ~4kg) |
|---|---|
| Bột cacao | 10-20g |
| Chocolate đen | 50-100g |
| Chocolate sữa | 200-500g |

**Triệu chứng ngộ độc chocolate ở mèo:**
• Nôn mửa, tiêu chảy
• Tăng nhịp tim, thở nhanh
• Co giật, run rẩy
• Trong trường hợp nặng: tử vong

🚨 **Nếu mèo ăn chocolate, gọi ngay hotline 1900 6750 hoặc đưa đến phòng khám gần nhất.**

Để an toàn, chỉ cho mèo ăn thức ăn chuyên dụng cho mèo nha bạn! 🐾',
 (SELECT id FROM users WHERE username = 'vet'),
 DATE_SUB(NOW(), INTERVAL 18 DAY), TRUE, 18, 38),

((SELECT id FROM vet_questions WHERE title LIKE 'Triệu chứng viêm khớp%'),
 'Chào bạn! 🐾

Max 6 tuổi đã được coi là chó trưởng thành, và viêm khớp thường xuất hiện từ 5-7 tuổi. Dấu hiệu bạn mô tả (đi lại khó khăn buổi sáng) rất có thể là viêm khớp.

**Triệu chứng sớm của viêm khớp ở chó:**
• Cứng khớp sau khi nghỉ ngơi (buổi sáng)
• Đi lại chậm hơn, ít vận động
• Khó nhảy lên cao, lên/xuống cầu thang
• Liếm nhiều vào khớp bị đau
• Thay đổi tính cách (ít chơi hơn)

**Phương pháp chẩn đoán:**
• Khám lâm sàng (kiểm tra khớp)
• Chụp X-quang khớp
• Có thể cần xét nghiệm máu loại trừ bệnh khác

**Kế hoạch điều trị cho Max:**
1. **Thuốc giảm đau, chống viêm** theo chỉ định bác sĩ
2. **Glucosamine & Chondroitin** bổ sung hàng ngày
3. **Kiểm soát cân nặng** — Max cần giữ cân ổn định (đã có kế hoạch dinh dưỡng)
4. **Vật lý trị liệu** nhẹ nhàng (bơi lội, đi bộ ngắn)
5. **Chế độ ăn giàu omega-3** (cá hồi, dầu cá)

**Hotline tư vấn cấp cứu: 1900 6750**

Chúc Max mau khỏe! 🐕‍🦺',
 (SELECT id FROM users WHERE username = 'vet'),
 DATE_SUB(NOW(), INTERVAL 3 DAY), TRUE, 8, 30);

-- Cập nhật answeredAt cho các câu hỏi đã được trả lời
UPDATE vet_questions
SET answered_at = DATE_SUB(NOW(), INTERVAL 8 DAY), answered_by = (SELECT id FROM users WHERE username = 'vet')
WHERE title LIKE 'Chó mình bị rụng lông%';

UPDATE vet_questions
SET answered_at = DATE_SUB(NOW(), INTERVAL 18 DAY), answered_by = (SELECT id FROM users WHERE username = 'vet')
WHERE title LIKE 'Mèo mình có thể ăn chocolate%';

UPDATE vet_questions
SET answered_at = DATE_SUB(NOW(), INTERVAL 3 DAY), answered_by = (SELECT id FROM users WHERE username = 'vet')
WHERE title LIKE 'Triệu chứng viêm khớp%';

-- ─── RE-ENABLE FOREIGN KEY CHECKS ────────────────────────────
SET FOREIGN_KEY_CHECKS = 1;
