-- must be first: DECLARE has to come before every other statement in a script
declare var_day_int int64 default -10;

-- the function that was missing in your project
CREATE SCHEMA IF NOT EXISTS `ppltx-tutorial-dev-ilya.gamepltx`;
create or replace function `ppltx-tutorial-dev-ilya.gamepltx.get_random_value_by_probability`()
returns string
as (
  (select case when r < 0.6 then "1.0.0" when r < 0.8 then "1.1.0" else "1.2.0" end
   from (select rand() as r))
);

-- generate 10 rows form 1 to 10
create or replace table `ppltx-tutorial-dev-ilya.gamepltx.fact_sintetic`
as
SELECT
  -- row_num,
  `ppltx-tutorial-dev-ilya.gamepltx.get_random_value_by_probability`() as version,
    case when rand() < 0.7 then "ios" else "android" end as device,

  left(generate_uuid(), 8) AS uuid,
  -- current_timestamp() AS ts_now,
  timestamp_add(timestamp_trunc(current_timestamp(), day), INTERVAL cast(ceil(rand() * 60*24*60) as int64) second) as ts,
  "install" as event

FROM
  UNNEST(GENERATE_ARRAY(1, 10)) AS row_num
limit 0
 ;

----
--insert

insert into `ppltx-tutorial-dev-ilya.gamepltx.fact_sintetic`
SELECT
  -- row_num,
  `ppltx-tutorial-dev-ilya.gamepltx.get_random_value_by_probability`() as version,
    case when rand() < 0.7 then "ios" else "android" end as device,

  left(generate_uuid(), 8) AS uuid,
  -- current_timestamp() AS ts_now,
  timestamp_add(timestamp_trunc(current_timestamp(), day), INTERVAL cast(ceil(rand() * 86400) as int64) second) as ts,
  "install" as event

FROM
  UNNEST(GENERATE_ARRAY(1, 10)) AS row_num;

---------------------
/*

implement variable in the date_add function

*/

select
--  date_add(current_date(), INTERVAL 3 day) as d,
--  date_add(current_date(), INTERVAL var_day_int day) as d2,
 ---------
--  timestamp_add(current_timestamp(), INTERVAL var_day_int day) as d3,
 timestamp_add(timestamp_trunc(timestamp_add(current_timestamp(), INTERVAL var_day_int day), day), INTERVAL cast(ceil(rand() * 86400) as int64) second) as ts;

----------
/*

loop

*/

for element in (
SELECT
  row_num
FROM
  UNNEST(GENERATE_ARRAY(1, 3)) AS row_num
)
do

-- set var_day_int = element ;

SELECT
  element.row_num AS current_element,
  timestamp_add(current_timestamp(), INTERVAL element.row_num day);
END FOR;