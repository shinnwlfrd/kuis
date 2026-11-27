-- Skema untuk database baru. Untuk database dari versi sebelumnya, gunakan migration-multiquiz.sql.
CREATE TABLE IF NOT EXISTS quizzes (id uuid PRIMARY KEY, code text NOT NULL UNIQUE CHECK(code ~ '^[A-Z0-9]{6,12}$'), title text NOT NULL, duration integer NOT NULL CHECK(duration BETWEEN 30 AND 14400), is_active boolean NOT NULL DEFAULT false, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS questions (id uuid PRIMARY KEY, quiz_id uuid NOT NULL REFERENCES quizzes(id), body text NOT NULL, kind text NOT NULL CHECK(kind IN ('multiple','essay')), options jsonb NOT NULL DEFAULT '[]', correct integer, image_url text, created_at timestamptz NOT NULL DEFAULT now());
CREATE INDEX IF NOT EXISTS questions_quiz_id_idx ON questions(quiz_id);
CREATE TABLE IF NOT EXISTS attempts (id uuid PRIMARY KEY, quiz_id uuid NOT NULL REFERENCES quizzes(id), quiz_title text NOT NULL, token_hash text NOT NULL, name text NOT NULL, started_at timestamptz NOT NULL DEFAULT clock_timestamp(), deadline timestamptz NOT NULL, finished_at timestamptz, questions jsonb NOT NULL, answers jsonb, essay_scores jsonb NOT NULL DEFAULT '{}', score numeric, status text NOT NULL DEFAULT 'active' CHECK(status IN ('active','review','finished')));
CREATE INDEX IF NOT EXISTS attempts_quiz_id_idx ON attempts(quiz_id);
CREATE TABLE IF NOT EXISTS login_limits (id boolean PRIMARY KEY DEFAULT true CHECK(id), failed integer NOT NULL DEFAULT 0, blocked_until timestamptz);
INSERT INTO login_limits(id) VALUES(true) ON CONFLICT DO NOTHING;
