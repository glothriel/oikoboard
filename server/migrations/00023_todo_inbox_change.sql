-- +goose Up

-- An entry about someone else changing a task assigned to the member. The kind
-- stays "reply" (older apps only know mention/reply/assigned and parse it
-- strictly); this column lets newer apps word it. Null for all other entries.
ALTER TABLE todo_inbox ADD COLUMN change text
    CHECK (change IN ('completed', 'reopened', 'deleted', 'edited'));

-- +goose Down
ALTER TABLE todo_inbox DROP COLUMN change;
