-- KHUSUS database dari schema.sql versi awal. Cadangkan database sebelum menjalankan.
-- Kuis lama dipertahankan dengan kode LAMA2026 dan dinonaktifkan; ubah kode di dashboard.
BEGIN;
CREATE TABLE quizzes (id uuid PRIMARY KEY, code text NOT NULL UNIQUE CHECK(code ~ '^[A-Z0-9]{6,12}$'), title text NOT NULL, duration integer NOT NULL CHECK(duration BETWEEN 30 AND 14400), is_active boolean NOT NULL DEFAULT false, created_at timestamptz NOT NULL DEFAULT now());
INSERT INTO quizzes(id,code,title,duration) SELECT 'd0d20c2d-4a6f-468c-b0fd-646306da6f31','LAMA2026',title,duration FROM settings WHERE id=true;
ALTER TABLE questions ADD COLUMN quiz_id uuid REFERENCES quizzes(id);
UPDATE questions SET quiz_id='d0d20c2d-4a6f-468c-b0fd-646306da6f31';
ALTER TABLE questions ALTER COLUMN quiz_id SET NOT NULL;
CREATE INDEX questions_quiz_id_idx ON questions(quiz_id);
ALTER TABLE attempts ADD COLUMN quiz_id uuid REFERENCES quizzes(id), ADD COLUMN quiz_title text;
UPDATE attempts SET quiz_id='d0d20c2d-4a6f-468c-b0fd-646306da6f31',quiz_title=(SELECT title FROM quizzes WHERE id='d0d20c2d-4a6f-468c-b0fd-646306da6f31');
ALTER TABLE attempts ALTER COLUMN quiz_id SET NOT NULL, ALTER COLUMN quiz_title SET NOT NULL;
CREATE INDEX attempts_quiz_id_idx ON attempts(quiz_id);
COMMIT;
