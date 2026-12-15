-- generate a loop over array of 4 elements
DECLARE
  my_array ARRAY<INT64>;

SET
  my_array = [10,
  20,
  30,
  40];

FOR element IN (
  SELECT
    *
  FROM
    UNNEST(my_array) AS element) DO
SELECT
  element.element AS current_element;
END
  FOR;