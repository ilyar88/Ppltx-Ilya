SELECT
  current_timestamp() as ts,
  cast(current_date() as timestamp ) as ts_1,
  timestamp_trunc(current_timestamp(), day) as ts_day,
  timestamp_trunc(current_timestamp(), week) as ts_week,
  timestamp_trunc(current_timestamp(), month) as ts_month,
  timestamp_trunc(current_timestamp(), year)  as ts_year,

  rand() AS random_number,
  rand() * 6 AS dice,
  cast(ceil(rand() * 6) as int64) AS dice_int,
  cast(ceil(rand() * 60*24*60) as int64) AS seconds,
  cast(0.2  as int64)
  -- ceil(5.6) as c_1,
  -- ceil(0.2) as c_2,
  -- floor(5.6) as f_1,
  -- floor(0.2) as f_2