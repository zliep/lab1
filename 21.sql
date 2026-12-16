
DROP TABLE IF EXISTS work_schedules CASCADE;
DROP TABLE IF EXISTS post_offices CASCADE;


CREATE TABLE post_offices (
    post_office_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    address VARCHAR(200) NOT NULL,
    city VARCHAR(100) NOT NULL,
    district VARCHAR(100) NOT NULL,
    postal_code CHAR(6) NOT NULL
        CHECK (postal_code ~ '^[0-9]{6}$'),
    phone VARCHAR(20) NOT NULL
);

CREATE TABLE work_schedules (
    post_office_id INTEGER NOT NULL,
    department_id INTEGER NOT NULL
        CHECK (department_id > 0),
    weekday VARCHAR(11) NOT NULL
        CHECK (weekday IN (
            'Понедельник',
            'Вторник',
            'Среда',
            'Четверг',
            'Пятница',
            'Суббота',
            'Воскресенье'
        )),
    opening_time TIME NOT NULL,
    closing_time TIME NOT NULL,
    break_start TIME,
    break_end TIME,

    CONSTRAINT pk_work_schedules
        PRIMARY KEY (post_office_id, department_id, weekday),

    CONSTRAINT fk_schedule_post_office
        FOREIGN KEY (post_office_id)
        REFERENCES post_offices (post_office_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT chk_working_hours
        CHECK (opening_time < closing_time),

    CONSTRAINT chk_break_pair
        CHECK (
            (break_start IS NULL AND break_end IS NULL)
            OR
            (break_start IS NOT NULL AND break_end IS NOT NULL)
        ),

    CONSTRAINT chk_break_within_working_hours
        CHECK (
            break_start IS NULL
            OR (
                opening_time <= break_start
                AND break_start < break_end
                AND break_end <= closing_time
            )
        )
);