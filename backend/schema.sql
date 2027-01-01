CREATE TABLE users (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE user_profile (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE,

    name VARCHAR(50) NOT NULL,
    surname VARCHAR(50) NOT NULL,
    username VARCHAR(50) UNIQUE,

    location VARCHAR(255) NOT NULL,
    birthday DATE NOT NULL,
    gender VARCHAR(20) NOT NULL,

    height SMALLINT,
    bio VARCHAR(500),

    CONSTRAINT fk_profile_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,

    CONSTRAINT chk_profile_height
        CHECK (height IS NULL OR height > 0),

    CONSTRAINT chk_profile_birthday
        CHECK (birthday <= CURRENT_DATE)
);


CREATE TABLE user_photos (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    profile_id INTEGER NOT NULL,
    url VARCHAR(2048) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_photo_profile
        FOREIGN KEY (profile_id)
        REFERENCES user_profile(id)
        ON DELETE CASCADE
);


CREATE TABLE interests (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);


CREATE TABLE profile_interests (
    profile_id INTEGER NOT NULL,
    interest_id INTEGER NOT NULL,

    PRIMARY KEY (profile_id, interest_id),

    CONSTRAINT fk_profile_interest_profile
        FOREIGN KEY (profile_id)
        REFERENCES user_profile(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_profile_interest_interest
        FOREIGN KEY (interest_id)
        REFERENCES interests(id)
        ON DELETE CASCADE
);


CREATE TABLE preferences (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    profile_id INTEGER NOT NULL UNIQUE,

    min_age SMALLINT NOT NULL DEFAULT 18,
    max_age SMALLINT NOT NULL DEFAULT 99,
    max_distance INTEGER,

    gender VARCHAR(20) NOT NULL,
    intention VARCHAR(50) NOT NULL,

    CONSTRAINT fk_preferences_profile
        FOREIGN KEY (profile_id)
        REFERENCES user_profile(id)
        ON DELETE CASCADE,

    CONSTRAINT chk_age_range
        CHECK (
            min_age >= 18
            AND max_age >= min_age
        ),

    CONSTRAINT chk_max_distance
        CHECK (max_distance IS NULL OR max_distance > 0)
);

CREATE TABLE chat (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    topic VARCHAR(50),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE chat_participants (
    conversation_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,

    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (conversation_id, user_id),

    CONSTRAINT fk_chat_participants_chat
        FOREIGN KEY (conversation_id)
        REFERENCES chat(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_chat_participants_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
);

CREATE TABLE messages (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    chat_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,

    content TEXT NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    read_at TIMESTAMPTZ,

    CONSTRAINT fk_message_participant
        FOREIGN KEY (chat_id, user_id)
        REFERENCES chat_participants(conversation_id, user_id)
        ON DELETE CASCADE,

    CONSTRAINT chk_message_content
        CHECK (LENGTH(TRIM(content)) > 0),

    CONSTRAINT chk_message_read_at
        CHECK (read_at IS NULL OR read_at >= created_at)
);

CREATE INDEX idx_user_photos_profile_id
    ON user_photos(profile_id);

CREATE INDEX idx_profile_interests_interest_id
    ON profile_interests(interest_id);

CREATE INDEX idx_chat_participants_user_id
    ON chat_participants(user_id);

CREATE INDEX idx_messages_chat_created
    ON messages(chat_id, created_at DESC);