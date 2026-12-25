-- YouMate dating-domain schema.
-- Run this once against the existing "career" PostgreSQL database before deploying
-- the service branches. Existing medusa.users records remain the source of identity.
CREATE SCHEMA IF NOT EXISTS dating;

CREATE TABLE IF NOT EXISTS dating.mobile_otp_challenges (
    id BIGSERIAL PRIMARY KEY,
    phone VARCHAR(20) NOT NULL,
    otp_hash VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMPTZ NOT NULL,
    verified_at TIMESTAMPTZ,
    attempts SMALLINT NOT NULL DEFAULT 0 CHECK (attempts BETWEEN 0 AND 10),
    provider_request_id VARCHAR(120)
);
CREATE INDEX IF NOT EXISTS idx_dating_otp_phone_created
    ON dating.mobile_otp_challenges (phone, created_at DESC);

CREATE TABLE IF NOT EXISTS dating.profiles (
    user_id BIGINT PRIMARY KEY,
    headline VARCHAR(100),
    about_me TEXT,
    relationship_goal VARCHAR(40),
    occupation VARCHAR(120),
    education VARCHAR(120),
    latitude NUMERIC(10,7),
    longitude NUMERIC(10,7),
    is_discoverable BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_dating_profiles_discoverable
    ON dating.profiles (is_discoverable, updated_at DESC);

CREATE TABLE IF NOT EXISTS dating.profile_photos (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    photo_url TEXT NOT NULL,
    caption VARCHAR(180),
    position SMALLINT NOT NULL DEFAULT 0,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_dating_profile_photo_position UNIQUE (user_id, position)
);
CREATE INDEX IF NOT EXISTS idx_dating_profile_photos_user
    ON dating.profile_photos (user_id, position);

CREATE TABLE IF NOT EXISTS dating.profile_interests (
    user_id BIGINT NOT NULL,
    interest VARCHAR(60) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, interest)
);

CREATE TABLE IF NOT EXISTS dating.preferences (
    user_id BIGINT PRIMARY KEY,
    min_age SMALLINT NOT NULL DEFAULT 18 CHECK (min_age >= 18),
    max_age SMALLINT NOT NULL DEFAULT 99 CHECK (max_age >= min_age AND max_age <= 99),
    distance_km SMALLINT NOT NULL DEFAULT 50 CHECK (distance_km BETWEEN 1 AND 500),
    gender_preferences TEXT,
    relationship_goals TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS dating.swipes (
    id BIGSERIAL PRIMARY KEY,
    actor_user_id BIGINT NOT NULL,
    target_user_id BIGINT NOT NULL,
    action VARCHAR(10) NOT NULL CHECK (action IN ('LIKE', 'PASS')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_dating_swipe_pair UNIQUE (actor_user_id, target_user_id),
    CONSTRAINT ck_dating_swipe_not_self CHECK (actor_user_id <> target_user_id)
);
CREATE INDEX IF NOT EXISTS idx_dating_swipes_target_action
    ON dating.swipes (target_user_id, actor_user_id, action);

CREATE TABLE IF NOT EXISTS dating.matches (
    id BIGSERIAL PRIMARY KEY,
    user_one_id BIGINT NOT NULL,
    user_two_id BIGINT NOT NULL,
    status VARCHAR(15) NOT NULL DEFAULT 'ACTIVE'
        CHECK (status IN ('ACTIVE', 'UNMATCHED')),
    matched_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    unmatched_at TIMESTAMPTZ,
    unmatched_by_user_id BIGINT,
    CONSTRAINT uq_dating_match_pair UNIQUE (user_one_id, user_two_id),
    CONSTRAINT ck_dating_match_order CHECK (user_one_id < user_two_id)
);
CREATE INDEX IF NOT EXISTS idx_dating_matches_user_one
    ON dating.matches (user_one_id, status, matched_at DESC);
CREATE INDEX IF NOT EXISTS idx_dating_matches_user_two
    ON dating.matches (user_two_id, status, matched_at DESC);

CREATE TABLE IF NOT EXISTS dating.user_blocks (
    id BIGSERIAL PRIMARY KEY,
    blocker_user_id BIGINT NOT NULL,
    blocked_user_id BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_dating_block_pair UNIQUE (blocker_user_id, blocked_user_id),
    CONSTRAINT ck_dating_block_not_self CHECK (blocker_user_id <> blocked_user_id)
);
CREATE INDEX IF NOT EXISTS idx_dating_blocks_blocked
    ON dating.user_blocks (blocked_user_id, blocker_user_id);

CREATE TABLE IF NOT EXISTS dating.user_reports (
    id BIGSERIAL PRIMARY KEY,
    reporter_user_id BIGINT NOT NULL,
    reported_user_id BIGINT NOT NULL,
    category VARCHAR(40) NOT NULL,
    details TEXT,
    status VARCHAR(15) NOT NULL DEFAULT 'PENDING'
        CHECK (status IN ('PENDING', 'REVIEWED', 'ACTIONED', 'DISMISSED')),
    reviewed_by_user_id BIGINT,
    reviewed_at TIMESTAMPTZ,
    resolution_notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT ck_dating_report_not_self CHECK (reporter_user_id <> reported_user_id)
);
CREATE INDEX IF NOT EXISTS idx_dating_reports_status_created
    ON dating.user_reports (status, created_at DESC);

CREATE TABLE IF NOT EXISTS dating.messages (
    id BIGSERIAL PRIMARY KEY,
    match_id BIGINT NOT NULL REFERENCES dating.matches(id) ON DELETE CASCADE,
    sender_user_id BIGINT NOT NULL,
    body TEXT NOT NULL CHECK (char_length(body) BETWEEN 1 AND 5000),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    read_at TIMESTAMPTZ
);
CREATE INDEX IF NOT EXISTS idx_dating_messages_match_id
    ON dating.messages (match_id, id DESC);

CREATE TABLE IF NOT EXISTS dating.date_plans (
    id BIGSERIAL PRIMARY KEY,
    match_id BIGINT NOT NULL REFERENCES dating.matches(id) ON DELETE CASCADE,
    created_by_user_id BIGINT NOT NULL,
    invited_user_id BIGINT NOT NULL,
    title VARCHAR(120) NOT NULL,
    scheduled_at TIMESTAMPTZ NOT NULL,
    google_place_id VARCHAR(255),
    place_name VARCHAR(180),
    address TEXT,
    notes TEXT,
    status VARCHAR(15) NOT NULL DEFAULT 'PENDING'
        CHECK (status IN ('PENDING', 'ACCEPTED', 'DECLINED', 'CANCELLED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_dating_date_plans_users
    ON dating.date_plans (created_by_user_id, invited_user_id, scheduled_at DESC);

CREATE TABLE IF NOT EXISTS dating.saved_places (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    google_place_id VARCHAR(255) NOT NULL,
    place_name VARCHAR(180) NOT NULL,
    address TEXT,
    latitude NUMERIC(10,7),
    longitude NUMERIC(10,7),
    maps_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_dating_saved_place UNIQUE (user_id, google_place_id)
);
CREATE INDEX IF NOT EXISTS idx_dating_saved_places_user
    ON dating.saved_places (user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS dating.gifts (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(180) NOT NULL,
    description TEXT,
    category VARCHAR(60),
    image_url TEXT,
    product_url TEXT,
    affiliate_url TEXT NOT NULL,
    price NUMERIC(12,2),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_dating_gifts_active_sort
    ON dating.gifts (is_active, sort_order, id);

CREATE TABLE IF NOT EXISTS dating.gift_clicks (
    id BIGSERIAL PRIMARY KEY,
    gift_id BIGINT NOT NULL REFERENCES dating.gifts(id),
    user_id BIGINT,
    clicked_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_dating_gift_clicks_gift
    ON dating.gift_clicks (gift_id, clicked_at DESC);

CREATE TABLE IF NOT EXISTS dating.partner_offers (
    id BIGSERIAL PRIMARY KEY,
    business_name VARCHAR(180) NOT NULL,
    google_place_id VARCHAR(255),
    title VARCHAR(140) NOT NULL,
    description TEXT,
    city VARCHAR(100),
    address TEXT,
    offer_code VARCHAR(60),
    discount_label VARCHAR(80),
    starts_at TIMESTAMPTZ,
    ends_at TIMESTAMPTZ,
    status VARCHAR(15) NOT NULL DEFAULT 'PENDING'
        CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'EXPIRED')),
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    created_by_user_id BIGINT NOT NULL,
    reviewed_by_user_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_dating_partner_offers_public
    ON dating.partner_offers (status, city, is_featured, ends_at);
