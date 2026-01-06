
-- 28-08-2024
--1. Management wants to see all the users that did not login in the past 5 months
--return :username

select user_id, max(login_timestamp)
from P5_login
group by user_id
having max(login_timestamp) < DATE '2024-06-28' - INTERVAL '5 months'
--dateadd(month, -5, '2024-08-28' )

select distinct user_id from p5_login
where user_id not in (
select user_id
from P5_login
group by user_id
having max(login_timestamp) > DATE '2024-06-28' - INTERVAL '5 months'
)



--2. for the business unit's quartely analysis, find how many sessions and how many users were there at each quarter

select count(distinct user_id) total_users, count(session_id) total_sessions,
	date_trunc('quarter',login_timestamp) quarter_start_date --extract(quarter from login_timestamp) quarter
from p5_login
group by quarter_start_date order by 3

--date_trunc gives the quarter number/name

select date_trunc('quarter',login_timestamp) 
from p5_login

--3. display user id logedin in january 2024 and not in november 2023

select * 
from p5_login
where date_trunc('month',login_timestamp) = DATE '2024-01-01'
and date_trunc('month',login_timestamp) != DATE '2023-11-01'
order by 1

--date_trunc gives the month number/name

select * 
from p5_login
where login_timestamp between '2024-01-01' and '2024-01-31'
and user_id not in (
	select user_id 
	from p5_login
	where login_timestamp between '2023-01-01' and '2023-01-30'
	)
	order by 1

--4. add to the query from 2 percentage change in sessions from last quarter.
-- return: first day of the quarter, session_cnt, session_cnt_prev, session_percentage_change
with cte as (
	select count(distinct user_id) total_users, count(session_id) total_sessions,
		date_trunc('quarter',login_timestamp) quarter_start_date --extract(quarter from login_timestamp) quarter
	from p5_login
	group by quarter_start_date 
)select * ,
	lag(total_sessions,1) over(order by quarter_start_date) previous_session,
	round(100 * (total_sessions- lag(total_sessions,1) over(order by quarter_start_date)) / lag(total_sessions,1) over(order by quarter_start_date),2)
from cte


--5. display the user that had the highest session score for each day
-- date, username, score
with cte as
	(select
		user_id, date( login_timestamp) login_date,
		sum(session_score) session_score
	from p5_login
	group by user_id, date( login_timestamp)
	),
ranked as (
	select * ,
	row_number() over(partition by login_date order by session_score) ranking
	from cte
	)
select * from ranked
	where ranking=1

--6. to identify the best users- return the users that had a session on every single day since their first login
-- user_id
--28-06-2024
select 
	user_id,
	min(date(login_timestamp)) first_login,
	max(date(login_timestamp)) last_login,
	max(date(login_timestamp))- min(date(login_timestamp))+1 no_of_login_required,
	count(login_timestamp) no_of_actual_logins
from p5_login
group by user_id
having max(date(login_timestamp))- min(date(login_timestamp))+1 = count(login_timestamp) 
order by 1


--7. on what date there are no login at all?
--login_dates
WITH LOGIN_DATES AS (
	select 
		MIN(DATE(login_timestamp)) FIRST_LOGIN,
		MAX(DATE(login_timestamp)) LAST_LOGIN
	from p5_login
	),
ALL_DATES AS(
	SELECT 
	GENERATE_SERIES((SELECT FIRST_LOGIN FROM LOGIN_DATES), 
	(SELECT LAST_LOGIN FROM LOGIN_DATES), INTERVAL '1 DAY' )::DATE LOGIN_DATES
	)
SELECT LOGIN_DATES
FROM ALL_DATES
WHERE LOGIN_DATES NOT IN (SELECT DISTINCT DATE(login_timestamp) FROM P5_LOGIN )
ORDER BY 1



