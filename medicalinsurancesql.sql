-- example 
SELECT * FROM insurance limit 10;
select count(*) FROM insurance
select smoker, AVG(charges) AS avgcharges, COUNT(*) AS NO
FROM insurance
GROUP BY smoker;

-- 1:
ALTER TABLE insurance alter COLUMN bmi TYPE NUMERIC;
SELECT ROUND(AVG(bmi), 2) AS avg_bmi
FROM insurance;

-- 2:
select region, COUNT(*) as NO
from insurance
GROUP by region;

-- 3: 
select 
	case when children = 0 THEN 'No Children' else 'Has children' end as Parentstatus,
	Round(AVG(charges)::numeric,2) as avgcharges,
	COUNT(*) as n

from insurance
GROUP BY Parentstatus;

-- 4: rank by charges descending
SELECT *
from insurance
order by charges desc
LIMIt 5;

-- 5: group by sex and smoker status
SELECT sex, smoker, count(*) as n
from insurance
group by sex, smoker
order by sex, smoker;

--6: create bmi categories using CASE
SELECT
	case 
		when bmi < 18.5 Then 'Underweight'
		when bmi < 25 then 'Normal'
		when bmi <30 then 'Overweight'
		ELSE 'Obese'
	end as bmi_category,
	Round(AVG(charges)::numeric,2) as avgcharges,
	count(*) as n
from insurance
group by bmi_category;

--7: age bands
SElect 
	CASE
		when age < 29 then '18-29'
		when age < 44 then '30-44'
		when age < 59 then '45-59'
		else '60+'
	end as age_bands,
	round(avg(charges)::numeric,2) as avgcharges,
	COUNT(*) as n
from insurance
group by age_bands;

--8: region with highest average charges for smokers
SELECT
	region,
	Round(AVG(charges)::numeric,2) as avgcharges
from insurance
where smoker = 'yes'
group by region
order by avgcharges desc;

--9: using HAVING 
SELECT
	region,
	sex,
	Round(AVG(charges)::numeric,2) as avgcharges
from insurance
group by region, sex
having avg(charges) > 13000
order by avgcharges desc;

--10: 4 way comparison
select
	CASE
		when bmi< 30 and smoker = 'yes' then 'non-obese smoker'
		when bmi< 30 and smoker = 'no' then 'non-obese non-smoker'
		when smoker ='yes' then 'obese smoker'
		when smoker ='no' then 'obese non-smoker'
	end as bmismoker,
	round(avg(charges)::numeric,2) as avgcharges
from insurance
group by bmismoker;
	
--11: rank individuals by charges within their region
SELECT
	region,
	age,
	sex,
	charges,
	RANK() over(PARTITION BY region ORDER BY charges desc) as regionrank
from insurance;

--12: individual charges vs their smoker groups average
SELECT
	age,
	sex,
	smoker,
	charges,
	round(AVG(charges) over (partition by smoker):: numeric, 2) as smokeaverage,
	round((charges- AVG(charges) over (partition by smoker))::numeric, 2) as diff
from insurance;

--13: CTE intro bmi category and find percentage of smokers
with bmibucketed AS (
	SELECT
		*,
		CASE
			when bmi < 18.5 Then 'Underweight'
			when bmi < 25 then 'Normal'
			when bmi <30 then 'Overweight'
			ELSE 'Obese'
		end as bmi_category
	from insurance
)
SELECT
	bmi_category,
	count(*) as totalpeople,
	count(*) filter (where smoker = 'yes') as smokercount,
	round(
		100.0 * count(*) filter(where smoker = 'yes')/count(*),
		1
	) as percentagesmoker
from bmibucketed
group by bmi_category
order by percentagesmoker desc;

--14: top 3 highest charge per region

with ranked as (
	SELECT
		region,
		age,
		sex,
		charges,
		ROW_NUMBER() over (PARTITION BY region ORDER BY charges DESC) AS rn
	FROM insurance
)
SELECT region, age, sex, charges, rn
from ranked
where rn <= 3
order by region, rn;

--15: children vs charges with smoker as a confounder

SELECT
	children,
	smoker,
	round(AVG(charges)::numeric, 2) as avgcharges,
	count(*) as n
from insurance
group by children, smoker
order by smoker, children;

--16: Above average charges within smoker group with subquery

select age, sex, smoker, charges
from insurance i
where charges > (
	select avg(charges) from insurance where smoker = i.smoker
	);

--