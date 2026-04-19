CREATE TABLE feature_flags (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    is_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE feature_flag_rules (
    id SERIAL PRIMARY KEY,
    feature_flag_id INTEGER NOT NULL,
    rule_type VARCHAR(50) NOT NULL,
    rule_value VARCHAR(255) NOT NULL,
    FOREIGN KEY (feature_flag_id) REFERENCES feature_flags(id)
);

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL
);

CREATE TABLE user_feature_flags (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    feature_flag_id INTEGER NOT NULL,
    is_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (feature_flag_id) REFERENCES feature_flags(id)
);

INSERT INTO feature_flags (name, description, is_enabled) 
VALUES 
('beta_feature', 'This is a beta feature', TRUE),
('premium_feature', 'This is a premium feature', FALSE),
('free_feature', 'This is a free feature', TRUE);

INSERT INTO feature_flag_rules (feature_flag_id, rule_type, rule_value) 
VALUES 
(1, 'email', 'example.com'),
(2, 'role', 'admin'),
(3, 'plan', 'pro');

INSERT INTO users (username, email) 
VALUES 
('john_doe', 'johndoe@example.com'),
('jane_doe', 'janedoe@example.com'),
('admin', 'admin@example.com');

INSERT INTO user_feature_flags (user_id, feature_flag_id, is_enabled) 
VALUES 
(1, 1, TRUE),
(2, 2, FALSE),
(3, 3, TRUE);

CREATE FUNCTION get_feature_flag_status(user_id INTEGER, feature_flag_name VARCHAR(255))
RETURNS BOOLEAN AS $$
DECLARE
    feature_flag_id INTEGER;
    user_feature_flag_id INTEGER;
    feature_flag_status BOOLEAN;
BEGIN
    SELECT id INTO feature_flag_id 
    FROM feature_flags 
    WHERE name = feature_flag_name;

    SELECT id INTO user_feature_flag_id 
    FROM user_feature_flags 
    WHERE user_id = $1 AND feature_flag_id = feature_flag_id;

    IF user_feature_flag_id IS NOT NULL THEN
        SELECT is_enabled INTO feature_flag_status 
        FROM user_feature_flags 
        WHERE id = user_feature_flag_id;
    ELSE
        SELECT is_enabled INTO feature_flag_status 
        FROM feature_flags 
        WHERE id = feature_flag_id;
    END IF;

    RETURN feature_flag_status;
END;
$$ LANGUAGE plpgsql;

CREATE FUNCTION evaluate_feature_flag_rules(feature_flag_id INTEGER, user_id INTEGER)
RETURNS BOOLEAN AS $$
DECLARE
    rule_type VARCHAR(50);
    rule_value VARCHAR(255);
    user_email VARCHAR(255);
    user_role VARCHAR(50);
    user_plan VARCHAR(50);
BEGIN
    SELECT email INTO user_email 
    FROM users 
    WHERE id = user_id;

    SELECT rule_type, rule_value INTO rule_type, rule_value 
    FROM feature_flag_rules 
    WHERE feature_flag_id = $1;

    IF rule_type = 'email' THEN
        RETURN user_email LIKE '%' || rule_value;
    ELSIF rule_type = 'role' THEN
        RETURN user_role = rule_value;
    ELSIF rule_type = 'plan' THEN
        RETURN user_plan = rule_value;
    END IF;

    RETURN FALSE;
END;
$$ LANGUAGE plpgsql;