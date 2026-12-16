create database phase3;

use phase3;


DROP DATABASE IF EXISTS finance_gov_platform;
CREATE DATABASE finance_gov_platform CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE finance_gov_platform;

CREATE TABLE User (
    user_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    mobile_number VARCHAR(20) NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    account_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    country_code CHAR(2) NOT NULL DEFAULT 'IN',
    language_code VARCHAR(10) NOT NULL DEFAULT 'en',
    currency_code CHAR(3) NOT NULL DEFAULT 'INR',
    region_mode VARCHAR(20) NOT NULL DEFAULT 'DOMESTIC',
    consent_status BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_user_account_status CHECK (account_status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'ARCHIVED')),
    CONSTRAINT chk_user_region_mode CHECK (region_mode IN ('DOMESTIC', 'INTERNATIONAL'))
);

CREATE TABLE Provider (
    provider_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    provider_name VARCHAR(200) NOT NULL UNIQUE,
    provider_type VARCHAR(50) NOT NULL,
    country_code CHAR(2) NOT NULL,
    website_url VARCHAR(500) NOT NULL,
    regulatory_identifier VARCHAR(100) NULL UNIQUE,
    verification_status VARCHAR(20) NOT NULL DEFAULT 'UNVERIFIED',
    active_status BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_provider_type CHECK (provider_type IN ('COMPANY', 'INSURER', 'INVESTMENT_PROVIDER', 'ISSUER', 'GOVERNMENT_AUTHORITY')),
    CONSTRAINT chk_provider_https CHECK (website_url LIKE 'https://%'),
    CONSTRAINT chk_provider_verification CHECK (verification_status IN ('VERIFIED', 'PENDING', 'UNVERIFIED', 'REVOKED'))
);

CREATE TABLE Product (
    product_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    provider_id BIGINT NOT NULL,
    product_name VARCHAR(250) NOT NULL,
    product_type VARCHAR(50) NOT NULL,
    product_identifier VARCHAR(100) NOT NULL UNIQUE,
    country_region VARCHAR(100) NOT NULL,
    currency CHAR(3) NOT NULL,
    risk_level VARCHAR(30) NOT NULL,
    asset_class VARCHAR(50) NULL,
    sector VARCHAR(100) NULL,
    investment_horizon VARCHAR(50) NULL,
    official_url VARCHAR(500) NOT NULL,
    availability_status VARCHAR(30) NOT NULL DEFAULT 'AVAILABLE',
    last_verified_at TIMESTAMP NOT NULL,
    coverage_limits DECIMAL(18,6) NULL,
    deductible DECIMAL(18,6) NULL,
    waiting_period VARCHAR(100) NULL,
    exclusions TEXT NULL,
    renewal_rules TEXT NULL,
    premium_basis VARCHAR(100) NULL,
    CONSTRAINT fk_product_provider FOREIGN KEY (provider_id) REFERENCES Provider(provider_id) ON DELETE RESTRICT,
    CONSTRAINT chk_product_type CHECK (product_type IN ('SHARE', 'BOND', 'MUTUAL_FUND', 'ETF', 'GOLD_PRODUCT', 'GOVT_INSTRUMENT', 'INSURANCE_POLICY')),
    CONSTRAINT chk_product_risk CHECK (risk_level IN ('LOW', 'MODERATE', 'HIGH', 'VERY_HIGH', 'NOT_APPLICABLE')),
    CONSTRAINT chk_product_https CHECK (official_url LIKE 'https://%'),
    CONSTRAINT chk_product_availability CHECK (availability_status IN ('AVAILABLE', 'INACTIVE', 'ARCHIVED', 'SUSPENDED'))
);

CREATE TABLE ProductCategory (
    category_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    category_type VARCHAR(50) NOT NULL,
    description TEXT NULL,
    active_status BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_category_type CHECK (category_type IN ('ASSET_CLASS', 'SECTOR', 'INSURANCE_LINE', 'INSTRUMENT_GROUP'))
);

CREATE TABLE Product_Category_Mapping (
    product_id BIGINT NOT NULL,
    category_id BIGINT NOT NULL,
    classification_date DATE NOT NULL,
    classification_source VARCHAR(200) NOT NULL,
    is_primary_category BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (product_id, category_id),
    CONSTRAINT fk_pcm_product FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE RESTRICT,
    CONSTRAINT fk_pcm_category FOREIGN KEY (category_id) REFERENCES ProductCategory(category_id) ON DELETE RESTRICT
);

CREATE TABLE DataSource (
    source_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    source_name VARCHAR(200) NOT NULL,
    publisher_name VARCHAR(200) NOT NULL,
    source_url VARCHAR(500) NOT NULL UNIQUE,
    license_url VARCHAR(500) NULL,
    source_type VARCHAR(50) NOT NULL,
    region VARCHAR(100) NOT NULL,
    update_frequency VARCHAR(50) NOT NULL,
    retrieved_at TIMESTAMP NOT NULL,
    effective_at TIMESTAMP NULL,
    verification_status VARCHAR(20) NOT NULL,
    last_checked_at TIMESTAMP NOT NULL,
    CONSTRAINT chk_datasource_https CHECK (source_url LIKE 'https://%'),
    CONSTRAINT chk_datasource_type CHECK (source_type IN ('EXCHANGE_FEED', 'REGULATOR', 'GOVERNMENT_PORTAL', 'INSURER_DISCLOSURE', 'ISSUER_DOCUMENT')),
    CONSTRAINT chk_datasource_verification CHECK (verification_status IN ('VERIFIED', 'PENDING', 'STALE', 'UNVERIFIED'))
);

CREATE TABLE MarketObservation (
    observation_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    product_id BIGINT NOT NULL,
    source_id BIGINT NOT NULL,
    metric_name VARCHAR(50) NOT NULL,
    metric_value DECIMAL(18,6) NULL,
    currency_code CHAR(3) NOT NULL,
    unit VARCHAR(50) NOT NULL,
    observed_at TIMESTAMP NOT NULL,
    received_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_status VARCHAR(30) NOT NULL,
    quality_flag VARCHAR(30) NOT NULL,
    CONSTRAINT fk_obs_product FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE RESTRICT,
    CONSTRAINT fk_obs_source FOREIGN KEY (source_id) REFERENCES DataSource(source_id) ON DELETE RESTRICT,
    CONSTRAINT chk_obs_metric CHECK (metric_name IN ('OPEN', 'CLOSE', 'ADJUSTED_CLOSE', 'NAV', 'INDICATIVE_NAV', 'BID', 'ASK', 'LAST_TRADED_PRICE', 'YIELD', 'VOLUME', 'VOLATILITY', 'PREMIUM')),
    CONSTRAINT chk_obs_data_status CHECK (data_status IN ('REAL_TIME', 'DELAYED', 'HISTORICAL', 'STALE', 'UNAVAILABLE', 'MOCK')),
    CONSTRAINT chk_obs_quality_flag CHECK (quality_flag IN ('VERIFIED', 'MISSING', 'NOT_APPLICABLE', 'RESTATED', 'SPLIT_ADJUSTED', 'PROVISIONAL'))
);

CREATE TABLE GovernmentScheme (
    scheme_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    provider_id BIGINT NOT NULL,
    official_name VARCHAR(300) NOT NULL UNIQUE,
    plain_language_title VARCHAR(250) NOT NULL,
    description TEXT NOT NULL,
    eligibility_summary TEXT NOT NULL,
    government_level VARCHAR(30) NOT NULL,
    country_region VARCHAR(100) NOT NULL,
    application_url VARCHAR(500) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NULL,
    scheme_status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
    last_verified_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_scheme_provider FOREIGN KEY (provider_id) REFERENCES Provider(provider_id) ON DELETE RESTRICT,
    CONSTRAINT chk_scheme_gov_level CHECK (government_level IN ('CENTRAL', 'STATE', 'LOCAL', 'JOINT')),
    CONSTRAINT chk_scheme_https CHECK (application_url LIKE 'https://%'),
    CONSTRAINT chk_scheme_status CHECK (scheme_status IN ('ACTIVE', 'EXPIRED', 'ARCHIVED', 'UPCOMING'))
);

CREATE TABLE SchemeUpdate (
    scheme_update_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    scheme_id BIGINT NOT NULL,
    source_id BIGINT NOT NULL,
    update_title VARCHAR(250) NOT NULL,
    update_description TEXT NOT NULL,
    publication_date DATE NOT NULL,
    effective_date DATE NOT NULL,
    official_notice_url VARCHAR(500) NOT NULL,
    verification_status VARCHAR(20) NOT NULL,
    archived_status BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_update_scheme FOREIGN KEY (scheme_id) REFERENCES GovernmentScheme(scheme_id) ON DELETE RESTRICT,
    CONSTRAINT fk_update_source FOREIGN KEY (source_id) REFERENCES DataSource(source_id) ON DELETE RESTRICT,
    CONSTRAINT chk_update_https CHECK (official_notice_url LIKE 'https://%'),
    CONSTRAINT chk_update_verification CHECK (verification_status IN ('VERIFIED', 'PENDING', 'UNVERIFIED'))
);

CREATE TABLE Comparison (
    comparison_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    user_id BIGINT NOT NULL,
    comparison_name VARCHAR(200) NOT NULL,
    comparison_type VARCHAR(50) NOT NULL,
    comparison_status VARCHAR(20) NOT NULL DEFAULT 'DRAFT',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_comp_user FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE RESTRICT,
    CONSTRAINT chk_comp_type CHECK (comparison_type IN ('INSURANCE', 'EQUITY', 'MUTUAL_FUND', 'ETF', 'BOND', 'GOLD', 'GOVT_INSTRUMENT')),
    CONSTRAINT chk_comp_status CHECK (comparison_status IN ('DRAFT', 'COMPLETE', 'ARCHIVED'))
);

CREATE TABLE ComparisonItem (
    comparison_item_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    comparison_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    display_order INT NOT NULL,
    user_notes TEXT NULL,
    selected_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    captured_observation_at TIMESTAMP NULL,
    CONSTRAINT fk_ci_comparison FOREIGN KEY (comparison_id) REFERENCES Comparison(comparison_id) ON DELETE RESTRICT,
    CONSTRAINT fk_ci_product FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE RESTRICT,
    CONSTRAINT uq_comparison_product UNIQUE (comparison_id, product_id),
    CONSTRAINT chk_ci_display_order CHECK (display_order >= 1)
);

CREATE TABLE AIConversation (
    conversation_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    user_id BIGINT NOT NULL,
    conversation_title VARCHAR(200) NOT NULL,
    started_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMP NULL,
    conversation_status VARCHAR(20) NOT NULL DEFAULT 'OPEN',
    CONSTRAINT fk_conv_user FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE RESTRICT,
    CONSTRAINT chk_conv_status CHECK (conversation_status IN ('OPEN', 'CLOSED', 'ARCHIVED'))
);

CREATE TABLE AIMessage (
    message_id BIGINT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    conversation_id BIGINT NOT NULL,
    source_id BIGINT NULL,
    sender_type VARCHAR(20) NOT NULL,
    message_text TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    safety_label VARCHAR(40) NOT NULL,
    CONSTRAINT fk_msg_conversation FOREIGN KEY (conversation_id) REFERENCES AIConversation(conversation_id) ON DELETE RESTRICT,
    CONSTRAINT fk_msg_source FOREIGN KEY (source_id) REFERENCES DataSource(source_id) ON DELETE RESTRICT,
    CONSTRAINT chk_msg_sender CHECK (sender_type IN ('USER', 'ASSISTANT', 'SYSTEM')),
    CONSTRAINT chk_msg_safety CHECK (safety_label IN ('VERIFIED_FACT', 'UNCITED_EDUCATIONAL_SUMMARY', 'ESTIMATE_ASSUMPTION', 'USER_QUERY'))
);





INSERT INTO User (first_name, last_name, email, mobile_number, password_hash, account_status, country_code, language_code, currency_code, region_mode, consent_status) VALUES
('Vansh', 'Kaushal', 'vansh.kaushal@chitkara.edu.in', '+919876543210', '$2b$12$eImiTXuWVxfM37uY4JANjQ==', 'ACTIVE', 'IN', 'en', 'INR', 'DOMESTIC', TRUE),
('Ananya', 'Sharma', 'ananya.sharma@example.in', '+919811223344', '$2b$12$92IXUNpkjO0rOQ5byMi.Ye==', 'ACTIVE', 'IN', 'hi', 'INR', 'DOMESTIC', TRUE);

INSERT INTO Provider (provider_name, provider_type, country_code, website_url, regulatory_identifier, verification_status, active_status) VALUES
('Nippon India Mutual Fund', 'INVESTMENT_PROVIDER', 'IN', 'https://mf.nipponindiaim.com', 'SEBI-MF-022', 'VERIFIED', TRUE),
('SBI Funds Management Limited', 'INVESTMENT_PROVIDER', 'IN', 'https://www.sbimf.com', 'SEBI-MF-005', 'VERIFIED', TRUE),
('Ministry of Finance, Government of India', 'GOVERNMENT_AUTHORITY', 'IN', 'https://finmin.nic.in', 'GOI-MOF-001', 'VERIFIED', TRUE);

INSERT INTO Product (provider_id, product_name, product_type, product_identifier, country_region, currency, risk_level, asset_class, sector, investment_horizon, official_url, availability_status, last_verified_at, coverage_limits, deductible, waiting_period, exclusions, renewal_rules, premium_basis) VALUES
(1, 'Nippon India ETF Nifty 50 BeES', 'ETF', 'INF204KB14I2', 'India', 'INR', 'HIGH', 'Equity', 'Broad Market Index', '5+ Years', 'https://mf.nipponindiaim.com/FundsAndPerformance', 'AVAILABLE', '2026-11-10 10:00:00', NULL, NULL, NULL, NULL, NULL, NULL),
(2, 'SBI Nifty 50 ETF', 'ETF', 'INF200KA1FS1', 'India', 'INR', 'HIGH', 'Equity', 'Broad Market Index', '5+ Years', 'https://www.sbimf.com/en-us/etf/sbi-nifty-50-etf', 'AVAILABLE', '2026-11-10 10:15:00', NULL, NULL, NULL, NULL, NULL, NULL);

INSERT INTO ProductCategory (category_name, category_type, description, active_status) VALUES
('Large Cap Equity ETFs', 'ASSET_CLASS', 'Exchange-traded funds tracking top 50 large-cap Indian equities.', TRUE);

INSERT INTO Product_Category_Mapping (product_id, category_id, classification_date, classification_source, is_primary_category) VALUES
(1, 1, '2026-11-10', 'SEBI Scheme Categorization Circular', TRUE),
(2, 1, '2026-11-10', 'SEBI Scheme Categorization Circular', TRUE);

INSERT INTO DataSource (source_name, publisher_name, source_url, license_url, source_type, region, update_frequency, retrieved_at, effective_at, verification_status, last_checked_at) VALUES
('NSE India Market Data Feed', 'National Stock Exchange of India', 'https://www.nseindia.com', 'https://www.nseindia.com/terms-of-use', 'EXCHANGE_FEED', 'India', 'Daily End-of-Day', '2026-11-12 16:00:00', '2026-11-12 15:30:00', 'VERIFIED', '2026-11-12 16:05:00'),
('myScheme National Portal', 'Ministry of Electronics & IT (GoI)', 'https://www.myscheme.gov.in', NULL, 'GOVERNMENT_PORTAL', 'India', 'Ad-hoc Official Notifications', '2026-11-12 11:00:00', '2026-10-01 00:00:00', 'VERIFIED', '2026-11-12 11:05:00'),
('SEBI Investor Education Portal', 'Securities and Exchange Board of India', 'https://investor.sebi.gov.in', NULL, 'REGULATOR', 'India', 'Monthly', '2026-11-12 12:00:00', '2026-11-01 00:00:00', 'VERIFIED', '2026-11-12 12:05:00');

INSERT INTO MarketObservation (product_id, source_id, metric_name, metric_value, currency_code, unit, observed_at, data_status, quality_flag) VALUES
(1, 1, 'CLOSE', 274.850000, 'INR', 'Per Unit', '2026-11-11 15:30:00', 'HISTORICAL', 'VERIFIED'),
(2, 1, 'CLOSE', 261.200000, 'INR', 'Per Unit', '2026-11-12 15:30:00', 'DELAYED', 'VERIFIED');

INSERT INTO GovernmentScheme (provider_id, official_name, plain_language_title, description, eligibility_summary, government_level, country_region, application_url, start_date, end_date, scheme_status, last_verified_at) VALUES
(3, 'Pradhan Mantri Jan Dhan Yojana (PMJDY)', 'National Mission for Financial Inclusion Zero-Balance Account', 'Provides universal access to banking facilities with zero minimum balance, RuPay debit card, and accident insurance cover.', 'Any Indian citizen aged 10 years and above without an existing basic savings bank deposit account.', 'CENTRAL', 'India', 'https://pmjdy.gov.in', '2014-08-28', NULL, 'ACTIVE', '2026-11-12 11:05:00');

INSERT INTO SchemeUpdate (scheme_id, source_id, update_title, update_description, publication_date, effective_date, official_notice_url, verification_status, archived_status) VALUES
(1, 2, 'Extension of Overdraft Facility Age Limit to 65 Years', 'Ministry of Finance revised the upper age limit for availing the Rs. 10,000 overdraft facility under PMJDY from 60 to 65 years.', '2026-09-15', '2026-10-01', 'https://www.myscheme.gov.in/schemes/pmjdy', 'VERIFIED', FALSE);

INSERT INTO Comparison (user_id, comparison_name, comparison_type, comparison_status) VALUES
(1, 'Nifty 50 Index ETFs Comparison', 'ETF', 'COMPLETE');

INSERT INTO ComparisonItem (comparison_id, product_id, display_order, user_notes, captured_observation_at) VALUES
(1, 1, 1, 'Highest liquidity among Nifty 50 ETFs on NSE.', '2026-11-12 15:30:00'),
(1, 2, 2, 'Low expense ratio alternative from SBI Mutual Fund.', '2026-11-12 15:30:00');

INSERT INTO AIConversation (user_id, conversation_title, conversation_status) VALUES
(1, 'Understanding ETF Tracking Error and NAV', 'OPEN');

INSERT INTO AIMessage (conversation_id, source_id, sender_type, message_text, safety_label) VALUES
(1, NULL, 'USER', 'What is tracking error in a Nifty 50 ETF?', 'USER_QUERY'),
(1, 3, 'ASSISTANT', 'Tracking error measures how closely an ETF follows its benchmark index (Nifty 50). According to SEBI Investor guidelines, lower tracking error indicates closer index replication.', 'VERIFIED_FACT');



SHOW TABLES;




SELECT 
    u.first_name,
    c.comparison_name,
    ci.display_order,
    p.product_name,
    pr.provider_name,
    mo.metric_value,
    ds.publisher_name AS source_provider
FROM Comparison c
JOIN User u ON c.user_id = u.user_id
JOIN ComparisonItem ci ON c.comparison_id = ci.comparison_id
JOIN Product p ON ci.product_id = p.product_id
JOIN Provider pr ON p.provider_id = pr.provider_id
LEFT JOIN MarketObservation mo ON p.product_id = mo.product_id AND mo.metric_name = 'CLOSE'
LEFT JOIN DataSource ds ON mo.source_id = ds.source_id
ORDER BY c.comparison_id, ci.display_order;




SELECT 
    gs.official_name,
    pr.provider_name AS issuing_authority,
    su.update_title,
    su.effective_date,
    ds.source_name AS verifying_portal
FROM GovernmentScheme gs
JOIN Provider pr ON gs.provider_id = pr.provider_id
LEFT JOIN SchemeUpdate su ON gs.scheme_id = su.scheme_id
LEFT JOIN DataSource ds ON su.source_id = ds.source_id;












