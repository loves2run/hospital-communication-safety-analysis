----------------------------------------------------
-- Pearson Correlation 
----------------------------------------------------

select
	'nurse_comm_score vs clabsi_sir' as pair,
	ROUND(corr(nurse_comm_score, clabsi_sir)::numeric,3) as pearson_r,
	regr_count(nurse_comm_score, clabsi_sir) as n
from hospital_safety.communication_safety_comparison
union all
select
	'doctor_comm_score vs clabsi_sir' as pair,
	Round(corr(doctor_comm_score, clabsi_sir)::numeric,3) as pearson_r,
	regr_count(doctor_comm_score, clabsi_sir) as n
from hospital_safety.communication_safety_comparison
union all
select 
	'nurse_comm_score vs cauti_sir' as pair,
	ROUND(corr(nurse_comm_score, cauti_sir)::numeric,3) as pearson_r,
	regr_count(nurse_comm_score, cauti_sir) as n
from hospital_safety.communication_safety_comparison
union all
select 
	'doctor_comm_score vs cauti_sir' as pair,
	ROUND(corr(doctor_comm_score, cauti_sir)::numeric,3) as pearson_r,
	regr_count(doctor_comm_score, cauti_sir) as n
from hospital_safety.communication_safety_comparison
union all
select 
	'nurse_comm_score vs psi_90_score' as pair,
	ROUND(corr(nurse_comm_score, psi_90_score)::numeric,3) as pearson_r,
	regr_count(nurse_comm_score, psi_90_score) as n
from hospital_safety.communication_safety_comparison
union all
select 
	'doctor_comm_score vs psi_90_score' as pair,
	ROUND(corr(doctor_comm_score, psi_90_score)::numeric,3) as pearson_r,
	regr_count(doctor_comm_score, psi_90_score) as n
from hospital_safety.communication_safety_comparison;

/*
------------ Results and interpretation -----------------
|pair								|pearson_r	|n|

|nurse_comm_score vs clabsi_sir		|-0.095		|1920| 
|doctor_comm_score vs clabsi_sir	|-0.009		|1920| 
|nurse_comm_score vs cauti_sir		|0.031		|2197| 
|doctor_comm_score vs cauti_sir		|0.080		|2197| 
|nurse_comm_score vs psi_90_score	|-0.070		|2886| 
|doctor_comm_score vs psi_90_score	|-0.039		|2886| 

All correlations were very weak. Four of the six correlations were negative as expected, and nurse communication shows a small
but consistent negative association with CLABSI and PSI-90. Doctor communication vs CAUTI SIR showed a weak positive association.
Even the strongest association explained less than 1% of the variation in hospital CLABSI rates (nurse communication vs CLABSI_SIR).
*/


----------------------------------------------------
-- Spearman's Correlation Coefficient
----------------------------------------------------

with pair_data as (
	select
		nurse_comm_score as x,
		clabsi_sir as y
	from hospital_safety.communication_safety_comparison
	where
		nurse_comm_score is not null
		and clabsi_sir is not null
),
ranked as (
	select 
		rank() over (order by x)
			+ (count(*) over (partition by x) - 1) / 2.0 as rx,
		rank() over (order by y)
			+ (count(*) over (partition by y) - 1) / 2.0 as ry
	from pair_data
)
select ROUND(corr(rx, ry)::numeric, 3) as spearman_rho, count(*) as n
from ranked;

/*
 
 ------- Nurse Communication vs Clabsi SIR result ---------------
|spearman_rho			|n|

|-0.085	|1920|

*/

with pair_data as (
	select doctor_comm_score as x,
	clabsi_sir as y
	from hospital_safety.communication_safety_comparison
	where
		doctor_comm_score is not null 
		and clabsi_sir is not null
),
ranked as (
	select
		rank() over (order by x)
			+ (count(*) over (partition by x) - 1) / 2.0 as rx,
		rank() over (order by y)
			+ (count(*) over (partition by y) - 1) / 2.0 as ry
	from pair_data
)
select ROUND(corr(rx, ry)::numeric, 3) as spearman_rho, count(*) as n
from ranked;

/*
------- Doctor Communication vs Clabsi SIR result --------------------
|spearman_rho	|n|

|-0.008			|1920|
*/

with pair_data as (
	select nurse_comm_score as x,
	cauti_sir as y
	from hospital_safety.communication_safety_comparison
	where
		nurse_comm_score is not null 
		and cauti_sir is not null
),
ranked as (
	select
		rank() over (order by x)
			+ (count(*) over (partition by x) - 1) / 2.0 as rx,
		rank() over (order by y)
			+ (count(*) over (partition by y) - 1) / 2.0 as ry
	from pair_data
)
select ROUND(corr(rx, ry)::numeric, 3) as spearman_rho, count(*) as n
from ranked;

/*
------- Nurse Communication vs Cauti SIR result --------------------
|spearman_rho	|n|

|0.020			|2197|
*/

with pair_data as (
	select doctor_comm_score as x,
	cauti_sir as y
	from hospital_safety.communication_safety_comparison
	where
		doctor_comm_score is not null 
		and cauti_sir is not null
),
ranked as (
	select
		rank() over (order by x)
			+ (count(*) over (partition by x) - 1) / 2.0 as rx,
		rank() over (order by y)
			+ (count(*) over (partition by y) - 1) / 2.0 as ry
	from pair_data
)
select ROUND(corr(rx, ry)::numeric, 3) as spearman_rho, count(*) as n
from ranked;

/*
------- Doctor Communication vs Cauti SIR result --------------------
|spearman_rho	|n|

|0.069			|2197|
*/

with pair_data as (
	select nurse_comm_score as x,
	psi_90_score as y
	from hospital_safety.communication_safety_comparison
	where
		nurse_comm_score is not null 
		and psi_90_score is not null
),
ranked as (
	select
		rank() over (order by x)
			+ (count(*) over (partition by x) - 1) / 2.0 as rx,
		rank() over (order by y)
			+ (count(*) over (partition by y) - 1) / 2.0 as ry
	from pair_data
)
select ROUND(corr(rx, ry)::numeric, 3) as spearman_rho, count(*) as n
from ranked;

/*
------- Nurse Communication vs PSI-90 result --------------------
|spearman_rho	|n|

|-0.049		|2886|
*/

with pair_data as (
	select doctor_comm_score as x,
	psi_90_score as y
	from hospital_safety.communication_safety_comparison
	where
		doctor_comm_score is not null 
		and psi_90_score is not null
),
ranked as (
	select
		rank() over (order by x)
			+ (count(*) over (partition by x) - 1) / 2.0 as rx,
		rank() over (order by y)
			+ (count(*) over (partition by y) - 1) / 2.0 as ry
	from pair_data
)
select ROUND(corr(rx, ry)::numeric, 3) as spearman_rho, count(*) as n
from ranked;

/*
------- Doctor Communication vs PSI-90 result --------------------
|spearman_rho	|n|

|-0.024		|2886|
*/

/*
Spearman results were consistent in the direction with the Pearson for all six pairs. Slightly smaller magnitudes
suggest the findings are not driven by extreme values or tied zeros.

Pair                Pearson r   p        Spearman ρ   p        n
nurse vs CLABSI     −0.095      <0.001   −0.085       <0.001   1,920
doctor vs CLABSI    −0.009      0.6935   −0.008       0.7261   1,920
nurse vs CAUTI      +0.031      0.1463   +0.020       0.3488   2,197
doctor vs CAUTI     +0.080      0.0002   +0.069       0.0012   2,197
nurse vs PSI-90     −0.070      0.0002   −0.049       0.0085   2,886
doctor vs PSI-90    −0.039      0.0362   −0.024       0.1974   2,886

p-values (two-tailed) calculated in Excel from r (or ρ) and n; alpha = 0.05.
*/