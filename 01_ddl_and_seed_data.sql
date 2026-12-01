CREATE TABLE faculties (
    faculty_id   SERIAL PRIMARY KEY,
    faculty_name VARCHAR(50) NOT NULL,
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
	CONSTRAINT uq_faculties_names UNIQUE (faculty_name)
);

CREATE TABLE study_groups (
    group_id SERIAL,
    group_name VARCHAR(10) NOT NULL,
    faculty_id INTEGER NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_study_groups PRIMARY KEY (group_id),
    CONSTRAINT uq_group_name UNIQUE (group_name),
    CONSTRAINT fk_study_groups_faculty
        FOREIGN KEY (faculty_id) REFERENCES faculties (faculty_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE students (
    student_id SERIAL,
    full_name VARCHAR(50) NOT NULL,
    birth_date DATE NOT NULL,
    group_id INTEGER NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_students PRIMARY KEY (student_id),
    CONSTRAINT fk_students_group
        FOREIGN KEY (group_id) REFERENCES study_groups (group_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

INSERT INTO faculties (faculty_name) VALUES
('Факультет информационных технологий'),
('Экономический факультет');

INSERT INTO study_groups (group_name, faculty_id) VALUES
('ИТ-101', 1),
('ИТ-102', 1),
('ЭК-101', 2),
('ЭК-102', 2);

INSERT INTO students (full_name, birth_date, group_id) VALUES
('Анна Смирнова', '2006-03-12', 1),
('Иван Петров', '2005-11-08', 1),
('Мария Волкова', '2006-07-21', 2),
('Дмитрий Соколов', '2006-01-15', 2),
('Елена Кузнецова', '2005-09-30', 3),
('Алексей Морозов', '2006-05-04', 3),
('Ольга Новикова', '2006-08-19', 4),
('Сергей Лебедев', '2005-12-22', 4),
('Татьяна Попова', '2006-02-11', 1),
('Никита Орлов', '2006-06-27', 2);
