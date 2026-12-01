CREATE TABLE spec (
    id integer PRIMARY KEY,
    table_name text NOT NULL,
    column_name text NOT NULL,
    current_value integer NOT NULL,
    UNIQUE(table_name, column_name)
);

-- 2.
INSERT INTO spec (id, table_name, column_name, current_value) 
VALUES (1, 'spec', 'id', 1);

-- 3.
CREATE OR REPLACE FUNCTION get_next_id(p_table_name text, p_column_name text)
RETURNS integer
LANGUAGE plpgsql
AS $$
DECLARE
    v_next_val integer;
    v_max_val integer;
    v_new_spec_id integer;
    v_trigger_name text;
    v_trigger_exists boolean;
BEGIN
    UPDATE spec
    SET current_value = current_value + 1
    WHERE table_name = p_table_name AND column_name = p_column_name
    RETURNING current_value INTO v_next_val;

    IF FOUND THEN
        RETURN v_next_val;
    END IF;

    -- Если записи нет, ищем максимальное значение в целевой таблице
    EXECUTE format('SELECT COALESCE(MAX(%I), 0) FROM %I', p_column_name, p_table_name) 
    INTO v_max_val;

    -- Следующее значение
    v_next_val := v_max_val + 1;

    -- Рекурсивный вызов для получения ID для новой записи в spec
    v_new_spec_id := get_next_id('spec', 'id');

    -- Вставляем новую запись в спец. таблицу
    INSERT INTO spec (id, table_name, column_name, current_value)
    VALUES (v_new_spec_id, p_table_name, p_column_name, v_next_val);

    -- Создаём триггер только для не-spec таблиц
    IF p_table_name <> 'spec' THEN
        v_trigger_name := 'trg_sync_' || p_table_name || '_' || p_column_name;

        SELECT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = v_trigger_name)
        INTO v_trigger_exists;

        IF NOT v_trigger_exists THEN
            EXECUTE format(
                'CREATE TRIGGER %I
                 AFTER INSERT OR UPDATE OF %I ON %I
                 FOR EACH ROW
                 EXECUTE FUNCTION sync_spec_trigger(%L)',
                v_trigger_name, p_column_name, p_table_name, p_column_name
            );
        END IF;
    END IF;

    RETURN v_next_val;
END;
$$;

-- Вспомогательная триггерная функция для синхронизации
CREATE OR REPLACE FUNCTION sync_spec_trigger()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_new_val integer;
    v_current_spec_val integer;
BEGIN
    -- Получаем новое значение из вставленной/обновленной строки
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        v_new_val := (to_jsonb(NEW) ->> TG_ARGV[0])::integer;
    ELSE
        RETURN NULL;
    END IF;

    -- Получаем текущий максимум из spec
    SELECT current_value INTO v_current_spec_val
    FROM spec
    WHERE table_name = TG_TABLE_NAME AND column_name = TG_ARGV[0];

    -- Если новое значение превышает сохраненный максимум, обновляем spec
    IF v_new_val > v_current_spec_val THEN
        UPDATE spec
        SET current_value = v_new_val
        WHERE table_name = TG_TABLE_NAME AND column_name = TG_ARGV[0];
    END IF;

    RETURN NEW;
END;
$$;

-- 4.
SELECT get_next_id('spec', 'id');

-- 5.
SELECT * FROM spec;

-- 6.
SELECT get_next_id('spec', 'id');

-- 7.
SELECT * FROM spec;

-- 8-9.
CREATE TABLE test (id integer);
INSERT INTO test (id) VALUES (10);

-- 10.
SELECT get_next_id('test', 'id'); 

-- 11.
SELECT * FROM spec; 

-- 12.
SELECT get_next_id('test', 'id');

-- 13.
SELECT * FROM spec; 

-- 14.
CREATE TABLE test2 (num_value1 integer, num_value2 integer);

-- 15.
SELECT get_next_id('test2', 'num_value1');

-- 16.
SELECT * FROM spec;

-- 17.
SELECT get_next_id('test2', 'num_value1');

-- 18.
SELECT * FROM spec;

-- 19.
INSERT INTO test2 (num_value1, num_value2) VALUES (2, 13);

-- 20.
SELECT get_next_id('test2', 'num_value2');
-- 20.
SELECT * FROM spec;

-- 22.
SELECT get_next_id('test2', 'num_value1');
SELECT get_next_id('test2', 'num_value1');
SELECT get_next_id('test2', 'num_value1');
SELECT get_next_id('test2', 'num_value1');
SELECT get_next_id('test2', 'num_value1');

-- 23.
SELECT * FROM spec;

INSERT INTO test (id) VALUES (50);
SELECT * FROM spec WHERE table_name = 'test'; 

INSERT INTO test2 (num_value2) VALUES (100);
SELECT * FROM spec WHERE table_name = 'test2' AND column_name = 'num_value2';
SELECT get_next_id('test2', 'num_value2');

-- 24.
DROP FUNCTION IF EXISTS get_next_id(text, text);
DROP FUNCTION IF EXISTS sync_spec_trigger() CASCADE;

-- 25.
DROP TABLE IF EXISTS test CASCADE;
DROP TABLE IF EXISTS test2 CASCADE;
DROP TABLE IF EXISTS spec CASCADE;
