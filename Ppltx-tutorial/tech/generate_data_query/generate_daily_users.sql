/*

-- generate 1000 rows of data using the following SQL query:

*/

SELECT
  row_num,
  timestamp_add(cast(current_date() as timestamp), INTERVAL (cast(rand() * (24*60 * 60) as int64)) second) as time,
  round(rand() * (24*60 * 60),0) as unix_time,
  round(rand(),4) as rand_num,
  -- generate_uuid() as uuid,
  left(generate_uuid(),8) as uid
FROM
  UNNEST(GENERATE_ARRAY(1, 1000)) AS row_num;