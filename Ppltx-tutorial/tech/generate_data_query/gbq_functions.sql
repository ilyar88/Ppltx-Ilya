-- create function which return one of the five values by predefine probabilities
CREATE OR REPLACE FUNCTION
  `ppltx-tutorial-dev-ilya`.`gamepltx`.`get_random_value_by_probability`()
  RETURNS STRING AS (
    -- RAND() is called once (r), so every WHEN uses the same random number
    (SELECT
    CASE
      WHEN r < 0.1 THEN 'Value_A'  -- 10% probability
      WHEN r < 0.3 THEN 'Value_B'  -- 20% probability (0.1 to 0.3)
      WHEN r < 0.6 THEN 'Value_C'  -- 30% probability (0.3 to 0.6)
      WHEN r < 0.8 THEN 'Value_D'  -- 20% probability (0.6 to 0.8)
      ELSE 'Value_E'  -- 20% probability (0.8 to 1.0)
  END
    FROM (SELECT RAND() AS r))
    );
