
-- ============================================
-- USERS
-- ============================================

-- name: CreateUser :one
INSERT INTO users (email, password_hash)
VALUES ($1, $2)
RETURNING *;


-- name: GetUserByID :one
SELECT *
FROM users
WHERE id = $1;


-- name: GetUserByEmail :one
SELECT *
FROM users
WHERE email = $1;


-- name: ListUsers :many
SELECT *
FROM users
ORDER BY id;


-- name: UpdateUserEmail :one
UPDATE users
SET email = $2
WHERE id = $1
RETURNING *;


-- name: DeleteUser :exec
DELETE FROM users
WHERE id = $1;


-- ============================================
-- USER PROFILE
-- ============================================

-- name: CreateProfile :one
INSERT INTO user_profile (
    user_id,
    name,
    surname,
    username,
    location,
    birthday,
    gender,
    height,
    bio
)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
RETURNING *;


-- name: GetProfileByID :one
SELECT *
FROM user_profile
WHERE id = $1;


-- name: GetProfileByUserID :one
SELECT *
FROM user_profile
WHERE user_id = $1;


-- name: UpdateProfile :one
UPDATE user_profile
SET
    name = $2,
    surname = $3,
    username = $4,
    location = $5,
    birthday = $6,
    gender = $7,
    height = $8,
    bio = $9
WHERE id = $1
RETURNING *;


-- name: DeleteProfile :exec
DELETE FROM user_profile
WHERE id = $1;


-- ============================================
-- USER PHOTOS
-- ============================================

-- name: CreatePhoto :one
INSERT INTO user_photos (profile_id, url)
VALUES ($1, $2)
RETURNING *;


-- name: GetProfilePhotos :many
SELECT *
FROM user_photos
WHERE profile_id = $1
ORDER BY id;


-- name: DeletePhoto :exec
DELETE FROM user_photos
WHERE id = $1;


-- ============================================
-- INTERESTS
-- ============================================

-- name: CreateInterest :one
INSERT INTO interests (name)
VALUES ($1)
RETURNING *;


-- name: ListInterests :many
SELECT *
FROM interests
ORDER BY name;


-- name: GetInterestByID :one
SELECT *
FROM interests
WHERE id = $1;


-- name: AddProfileInterest :exec
INSERT INTO profile_interests (profile_id, interest_id)
VALUES ($1, $2)
ON CONFLICT (profile_id, interest_id) DO NOTHING;


-- name: GetProfileInterests :many
SELECT i.*
FROM interests i
JOIN profile_interests pi
    ON i.id = pi.interest_id
WHERE pi.profile_id = $1
ORDER BY i.name;


-- name: RemoveProfileInterest :exec
DELETE FROM profile_interests
WHERE profile_id = $1
AND interest_id = $2;


-- ============================================
-- PREFERENCES
-- ============================================

-- name: CreatePreferences :one
INSERT INTO preferences (
    profile_id,
    min_age,
    max_age,
    max_distance,
    gender,
    intention
)
VALUES ($1, $2, $3, $4, $5, $6)
RETURNING *;


-- name: GetPreferencesByProfileID :one
SELECT *
FROM preferences
WHERE profile_id = $1;


-- name: UpdatePreferences :one
UPDATE preferences
SET
    min_age = $2,
    max_age = $3,
    max_distance = $4,
    gender = $5,
    intention = $6
WHERE profile_id = $1
RETURNING *;


-- ============================================
-- CHATS
-- ============================================

-- name: CreateChat :one
INSERT INTO chat (topic)
VALUES ($1)
RETURNING *;


-- name: GetChatByID :one
SELECT *
FROM chat
WHERE id = $1;


-- name: ListUserChats :many
SELECT c.*
FROM chat c
JOIN chat_participants cp
    ON c.id = cp.conversation_id
WHERE cp.user_id = $1
ORDER BY c.created_at DESC;


-- name: DeleteChat :exec
DELETE FROM chat
WHERE id = $1;


-- ============================================
-- CHAT PARTICIPANTS
-- ============================================

-- name: AddChatParticipant :exec
INSERT INTO chat_participants (conversation_id, user_id)
VALUES ($1, $2);


-- name: GetChatParticipants :many
SELECT u.id, u.email
FROM users u
JOIN chat_participants cp
    ON u.id = cp.user_id
WHERE cp.conversation_id = $1
ORDER BY cp.joined_at;


-- name: RemoveChatParticipant :exec
DELETE FROM chat_participants
WHERE conversation_id = $1
AND user_id = $2;


-- ============================================
-- MESSAGES
-- ============================================

-- name: CreateMessage :one
INSERT INTO messages (chat_id, user_id, content)
VALUES ($1, $2, $3)
RETURNING *;


-- name: GetMessageByID :one
SELECT *
FROM messages
WHERE id = $1;


-- name: GetChatMessages :many
SELECT *
FROM messages
WHERE chat_id = $1
ORDER BY created_at ASC;


-- name: GetLatestChatMessages :many
SELECT *
FROM messages
WHERE chat_id = $1
ORDER BY created_at DESC
LIMIT $2;


-- name: MarkMessageAsRead :one
UPDATE messages
SET read_at = NOW()
WHERE id = $1
AND read_at IS NULL
RETURNING *;


-- name: DeleteMessage :exec
DELETE FROM messages
WHERE id = $1;
