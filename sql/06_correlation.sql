----------------------------------------------------
-- Pearson Correlation 
----------------------------------------------------

select
	'nurse_comm_score vs clabsi_sir' as pair,
	corr(nurse_comm_score, clabsi_sir) as pearson_r,
	regr_count(nurse_comm_score, clabsi_sir) as n
from hospital_safety.communication_safety_comparison
union all
select
	'doctor_comm_score vs clabsi_sir' as pair,
	corr(doctor_comm_score, clabsi_sir) as pearson_r,
	regr_count(doctor_comm_score, clabsi_sir) as n
from hospital_safety.communication_safety_comparison
union all
select 
	'nurse_comm_score vs cauti_sir' as pair,
	corr(nurse_comm_score, cauti_sir) as pearson_r,
	regr_count(nurse_comm_score, cauti_sir) as n
from hospital_safety.communication_safety_comparison
union all
select 
	'doctor_comm_score vs cauti_sir' as pair,
	corr(doctor_comm_score, cauti_sir) as pearson_r,
	regr_count(doctor_comm_score, cauti_sir) as n
from hospital_safety.communication_safety_comparison
union all
select 
	'nurse_comm_score vs psi_90_score' as pair,
	corr(nurse_comm_score, psi_90_score) as pearson_r,
	regr_count(nurse_comm_score, psi_90_score) as n
from hospital_safety.communication_safety_comparison
union all
select 
	'doctor_comm_score vs psi_90_score' as pair,
	corr(doctor_comm_score, psi_90_score) as pearson_r,
	regr_count(doctor_comm_score, psi_90_score) as n
from hospital_safety.communication_safety_comparison;

/*
------------ Results and interpretation -----------------
|pair								|pearson_r				|n|

|nurse_comm_score vs clabsi_sir		|-0.09533036487482947	|1920| 
|doctor_comm_score vs clabsi_sir	|-0.008668329875744764	|1920| 
|nurse_comm_score vs cauti_sir		|0.0312743401341767		|2197| 
|doctor_comm_score vs cauti_sir		|0.07995217823341284	|2197| 
|nurse_comm_score vs psi_90_score	|-0.07013625935549653	|2886| 
|doctor_comm_score vs psi_90_score	|-0.03942664496469083	|2886| 

All correlations were very weak. Four of the six correlations were negative as expected, and nurse communication shows a small
but consistent negative association with CLABSI and PSI-90. Doctor communication vs CAUTI SIR showed a weak positive association.
Even the strongest association explained less than 1% of the variation in hospital CLABSI rates (nurse communication vs CLABSI_SIR).
*/