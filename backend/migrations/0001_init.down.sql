DROP TABLE users;
DROP TABLE user_profile;
DROP TABLE user_photos;
DROP TABLE interests;
DROP TABLE profile_interests;
DROP TABLE preferences;
DROP TABLE chat;
DROP TABLE chat_participants;
DROP TABLE messages;

DROP INDEX idx_user_photos_profile_id;
DROP INDEX idx_profile_interests_interest_id;
DROP INDEX idx_chat_participants_user_id;
DROP INDEX idx_messages_chat_DROP;