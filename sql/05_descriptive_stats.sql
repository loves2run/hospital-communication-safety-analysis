-----------------------------------
-- Nurse Communication Score
-----------------------------------

select 	
	'nurse_comm_score' as variable,
	COUNT(nurse_comm_score) as n,
	COUNT(*) filter(where nurse_comm_score is null) as null_count,
	ROUND(AVG(nurse_comm_score),2) as mean,
	ROUND(PERCENTILE_CONT(0.5) within GROUP(order by nurse_comm_score)::numeric,2) as median,
	MIN(nurse_comm_score) as min_value,
	MAX(nurse_comm_score) as max_value,
	ROUND(STDDEV(nurse_comm_score),2) as std_dev
from hospital_safety.communication_safety_comparison;
-- variable			n		null_count	mean	median	min_value	max_value	std_dev
--nurse_comm_score	3956	836			79.80	80.00	50			100			6.05

/*
	For the nurse_comm_score variable there were a total of 3,956 hospitals out of the initial 4,792 
	where the nurse_comm_score was recorded. The nurse_comm_score was not reported for 836 hospitals, due 
	to CMS suppression (too few cases, results unavailable, or non-participating hospitals). Mean and median 
	scores are closely aligned (79.8 vs 80 respectively) indicating a symmetric distribution. With a standard 
	deviation of 6.05, about two-thirds of hospital nurse_comm_score values fell between 74-86%. The minimum 
	and maximum values for nurse_comm_score were 50 and 100 respectively.
*/


-----------------------------------
-- Doctor Communication Score
-----------------------------------

select
	'doctor_comm_score' as variable,
	COUNT(doctor_comm_score) as n,
	COUNT(*) filter(where doctor_comm_score is null) as null_count,
	ROUND(AVG(doctor_comm_score),2) as mean,
	ROUND(PERCENTILE_CONT(0.5) within GROUP(order by doctor_comm_score)::numeric,2) as median,
	MIN(doctor_comm_score) as min_value,
	MAX(doctor_comm_score) as max_value,
	ROUND(STDDEV(doctor_comm_score),2) as std_dev 
from hospital_safety.communication_safety_comparison;
--variable			n			null_count	mean	median	min_value	max_value	std_dev
--doctor_comm_score	3956		836			79.70	79.0	49			100			5.96

/*
	As was the case for nurse_comm_score, 3956 total hospitals had a reported value for the doctor_comm_score variable 
	out of 4,792 total. Again, there were 836 hospitals without a value listed for doctor_comm_score due to CMS 
	suppression (too few cases, results unavailable, or non-participating hospitals). Mean and median were also again 
	very close (79.70 vs 79 respectively). About two-thirds of hospitals had a doctor_comm_score value between 74 and 86%
	(i.e. within 1 standard deviation of the mean as was the case with nurse_comm_score). Minimum and maximum values were 49 and 100 respectively.
*/

-----------------------------------
-- CLABSI SIR
-----------------------------------

select
	'clabsi_sir' as variable,
	COUNT(clabsi_sir) as n,
	COUNT(*) filter(where clabsi_sir is null) as null_count,
	ROUND(AVG(clabsi_sir),3) as mean,
	ROUND(PERCENTILE_CONT(0.5) within GROUP(order by clabsi_sir)::numeric,3) as median,
	MIN(clabsi_sir) as min_value,
	MAX(clabsi_sir ) as max_value,
	ROUND(STDDEV(clabsi_sir),3) as std_dev 
from hospital_safety.communication_safety_comparison;
-- variable			n		null_count	mean	median	min_value	max_value	std_dev
-- clabsi_sir		1948	2844		0.589	0.482	0			9.87		0.657

/* 
    From the total dataset of 4,792 hospitals 1,948 (40.7%) had a reported value for the CLABSI standardized infection
    ratio (SIR). A total of 2,844 hospitals were not reported due to suppression by the Centers for Medicare 
    and Medicaid Services (CMS). This is primarily explained in that a SIR value is not calculated when predicted 
    infections are below 1.0. So these 1,948 hospitals are not a random sample, because smaller hospitals with fewer 
    central line days are systematically missing. The results describe larger, predominantly higher volume hospitals. Footnote 
    13 accounted for about 69% of missing SIR values across CLABSI and CAUTI combined (see changelog, 9/7/26). 59.3% of 
    hospitals had no reported CLABSI SIR. The SIR is a summary measure used by the 
    National Healthcare Safety Network (NHSN) to track healthcare associated infections (HAI). It is a ratio that divides 
    observed number of infections by the predicted number of infections based on the national baseline. The median value 
    for the CLABSI SIR was 0.482 while the mean value was 0.589. These values indicate that the average reporting hospital 
    had 41% fewer infections than predicted (median 52% fewer). The observed mean and median values demonstrate a positive skew. 
    The standard deviation was 0.657 and shows that there is relatively high variability amongst SIR values between institutions 
    demonstrating a long tail of facilities with much higher infection ratios. A Spearman correlation will be run as a sensitivity 
    check alongside Pearson, because the distribution is skewed. The minimum and maximum values were 0 and 9.87 which 
    supports a large spread in SIR values between facilities. Of note, 407 hospitals (21%) had a CLABSI SIR of exactly 0, meaning 
    no observed infections despite at least one predicted. 

    *** Spearman's correlation will be required.
    *** Add citation from changelog dated 9/7 Appendix E crosswalk in the CMS Hospital Downloadable Database dictionary
        and CDC's SIR methodology page.
        
    *** Do I need to consider device days for CLABSI and CAUTI??? After all, # of infections with lower device days would certainly
        play a role. If a hospital had less device days, then the chane of infection would in theory be lower, right???
*/

select COUNT(*)
from hospital_safety.communication_safety_comparison csc 
where clabsi_sir = 0;
-- 407 hospitals had a score of 0

select 
	COUNT(*) as total_rows,
	count(*) filter (where clabsi_sir is null) as null_rows,
	round (100.00 * COUNT(*) filter (where clabsi_sir is null) / count(*), 1) as pct_null
from hospital_safety.hai;
-- 4792 total rows
-- 2844 null_rows
--59.3 pct_null

select MIN(clabsi_predicted_cases)
from hospital_safety.hai
where clabsi_sir is not null;
-- confirmed 1 is the min value as stated in crosswalk

select
	facility_id,
	facility_name,
	clabsi_num_device_days,
	clabsi_predicted_cases,
	clabsi_observed_cases
from hospital_safety.hai
where clabsi_sir = 9.87;
-- 400061	HOSPITAL UNIVERSITARIO DE ADULTO	7807	7.295	72
-- Values verified against Healthcare_Associated_Infections-Hospital (raw file)

select 
	facility_id,
	facility_name,
	clabsi_sir, 
	clabsi_predicted_cases,
	clabsi_observed_cases
from hospital_safety.hai
where clabsi_sir is not null
	order by clabsi_sir desc limit 10;

-- 400061	HOSPITAL UNIVERSITARIO DE ADULTO					9.87	7.295	72
-- 400032	BAYAMON MEDICAL CENTER								8.737	1.259	11
-- 400015	SAN JUAN MUNICIPALITY HOSPITAL						7.842	2.423	19
-- 400127	ASEM												5.837	8.566	50
-- 400014	BELLA VISTA HOSPITAL								4.892	2.044	10
-- 400115	CENTRO MEDICO WILMA N VAZQUEZ						4.762	1.05	5
-- 400007	RYDER MEMORIAL HOSPITAL INC							4.163	2.162	9
-- 140046	GOOD SAMARITAN REGIONAL HLTH CENTER					3.904	1.793	7
-- 400103	MAYAGUEZ MEDICAL CENTER DR RAMON EMETERIO BETANCES	3.819	1.571	6
-- 140049	WEST SUBURBAN MEDICAL CENTER						3.74	2.674	10
-- Right skew with long tail of facilities with much higher infection ratios is confirmed
-- 8 of 10 of the above hospitals are from Puerto Rico (all except 140046 and 140049)

-----------------------------------
-- CAUTI SIR
-----------------------------------

select
	'cauti_sir' as variable,
	COUNT(cauti_sir) as n,
	COUNT(*) filter(where cauti_sir is null) as null_count,
	ROUND(AVG(cauti_sir),3) as mean,
	ROUND(PERCENTILE_CONT(0.5) within GROUP(order by cauti_sir)::numeric,3) as median,
	MIN(cauti_sir) as min_value,
	MAX(cauti_sir ) as max_value,
	ROUND(STDDEV(cauti_sir),3) as std_dev 
from hospital_safety.communication_safety_comparison;
-- Variable		n		null_count	mean	median	min_value	max_value	std_dev
-- cauti_sir	2240	2552		0.500	0.405	0			5.646		0.509

/*
	There were 2,240 hospitals (47%) with a reported value for the CAUTI SIR of the total 4,792 total hospitals in the dataset. 
	2,552 hospitals contained a null value for the same reasons as the CLABSI values, mainly because CMS does not calculate
	a SIR when predicted infections are below 1.0. The mean SIR value was 0.500 while the median SIR value was 0.405 
	indicating the average hospital had fewer infections than predicted (1.0 means exactly as expected). The distribution is
	right-skewed, with the mean above the median, a standard deviation of 0.509 and a maximum of 5.646. Only hospitals with
	at least one predicted infection are included, so the results describe large-volume hospitals. 518 hospitals (23%) had 
	a CAUTI SIR of exactly 0, meaning no observed infections despite at least one predicted.
*/

select COUNT(*)
from hospital_safety.communication_safety_comparison
where cauti_sir = 0;
-- 518 hospitals had a score of 0

-----------------------------------
-- PSI-90
-----------------------------------

select
	'psi_90_score' as variable,
	COUNT(psi_90_score) as n,
	COUNT(*) filter(where psi_90_score is null) as null_count,
	ROUND(AVG(psi_90_score),2) as mean,
	ROUND(PERCENTILE_CONT(0.5) within GROUP(order by psi_90_score)::numeric,2) as median,
	MIN(psi_90_score) as min_value,
	MAX(psi_90_score) as max_value,
	ROUND(STDDEV(psi_90_score),2) as std_dev 
from hospital_safety.communication_safety_comparison;
-- Variable		n		null_count	mean	median	min_value	max_value	std_dev
-- psi_90_score	2917	1875		1.00	0.96	0.4			3.16		0.19


--groupby to assess number/type of footnotes
select
	footnote,
	COUNT(*)
from hospital_safety.psi_90
group by footnote
order by count desc;
-- footnote	count
-- null		2841
-- 13		1364 (data could not be counted for current reporting period)
-- 5		142 (results were not available for current reporting period)
-- 19		170 (Not a participating hospital in IQR or OQR programs)
-- 29		60 *** (Measure calculated using partial performance period data due to an approved CMS exception)
-- 23		16 *** (Hospital or facility reported discrepancies in their claims data)
-- 1		199 (# of cases/patients too few to report)
--*** indicates footnotes that still contain a PSI-90 score. The other footnotes were null for PSI-90.

--look at highest values for psi_90
select 
	facility_id,
	facility_name,
	score
from hospital_safety.psi_90
where score is not null
	order by score desc limit 10;

-- 040020	ST BERNARDS MEDICAL CENTER						3.16
-- 080007	BEEBE MEDICAL CENTER							3.07
-- 250102	MISSISSIPPI BAPTIST MEDICAL CENTER				2.43
-- 330090	ARNOT OGDEN MEDICAL CENTER						2.28
-- 19048F	OVERTON BROOKS VA MEDICAL CENTER (SHREVEPORT)	2.25
-- 250058	SOUTH CENTRAL REG MED CTR						2.19
-- 110043	ST JOSEPH'S HOSPITAL - SAVANNAH					2.17
-- 330094	COLUMBIA MEMORIAL HOSPITAL						2.17
-- 100212	MARION COMMUNITY HOSPITAL						2.12
-- 330219	ERIE COUNTY MEDICAL CENTER						2.09

/*
	2,917 hospitals (60.9%) had a reported PSI-90 score. The PSI-90 is a hospital-level composite measure that summarizes patient 
	safety across multiple domains developed by the Agency for Healthcare Research and Quality (AHRQ). It is used by CMS to summarize 
	a hospital's rate of potentially preventable inpatient complications into a single weighted average. It includes the weighted 
	average of 10 component indicators such as inpatient falls with hip fracture, pressure injuries, postoperative sepsis and 
	perioperative blood clots to name a few. 1,875 hospitals did not have a listed PSI-90 score primarily because CMS could not 
	calculate the score for the reporting period (footnote 13, about 73%). Score interpretation is as follows: below 1.0 is a lower 
	rate of observed events than predicted; around 1.0 the observed events closely aligned with predicted events; above 1.0 is a higher 
	rate of observed adverse events than what was predicted. The mean score was 1.00 while the median was 0.96 indicating only a slight 
	positive skew. Minimum and maximum values were 0.4 and 3.16. Scores clustered tightly around 1.0 (standard deviation 0.19), with a 
	small number of hospitals scoring roughly 2 to 3 times the predicted rate.
*/


-----------------------------------
-- Combined Statistics All Measures
-----------------------------------

select *
from (
	select 	
		'nurse_comm_score' as variable,
		COUNT(nurse_comm_score) as n,
		COUNT(*) filter(where nurse_comm_score is null) as null_count,
		ROUND(AVG(nurse_comm_score),2) as mean,
		ROUND(PERCENTILE_CONT(0.5) within GROUP(order by nurse_comm_score)::numeric,2) as median,
		MIN(nurse_comm_score) as min_value,
		MAX(nurse_comm_score) as max_value,
		ROUND(STDDEV(nurse_comm_score),2) as std_dev
	from hospital_safety.communication_safety_comparison
	union all
	SELECT
		'doctor_comm_score' as variable,
		COUNT(doctor_comm_score) as n,
		COUNT(*) filter(where doctor_comm_score is null) as null_count,
		ROUND(AVG(doctor_comm_score),2) as mean,
		ROUND(PERCENTILE_CONT(0.5) within GROUP(order by doctor_comm_score)::numeric,2) as median,
		MIN(doctor_comm_score) as min_value,
		MAX(doctor_comm_score) as max_value,
		ROUND(STDDEV(doctor_comm_score),2) as std_dev 
	from hospital_safety.communication_safety_comparison
	union all
	select
		'clabsi_sir' as variable,
		COUNT(clabsi_sir) as n,
		COUNT(*) filter(where clabsi_sir is null) as null_count,
		ROUND(AVG(clabsi_sir),3) as mean,
		ROUND(PERCENTILE_CONT(0.5) within GROUP(order by clabsi_sir)::numeric,3) as median,
		MIN(clabsi_sir) as min_value,
		MAX(clabsi_sir ) as max_value,
		ROUND(STDDEV(clabsi_sir),3) as std_dev 
	from hospital_safety.communication_safety_comparison
	union all
	select
		'cauti_sir' as variable,
		COUNT(cauti_sir) as n,
		COUNT(*) filter(where cauti_sir is null) as null_count,
		ROUND(AVG(cauti_sir),3) as mean,
		ROUND(PERCENTILE_CONT(0.5) within GROUP(order by cauti_sir)::numeric,3) as median,
		MIN(cauti_sir) as min_value,
		MAX(cauti_sir ) as max_value,
		ROUND(STDDEV(cauti_sir),3) as std_dev 
	from hospital_safety.communication_safety_comparison
	union all
	select
		'psi_90_score' as variable,
		COUNT(psi_90_score) as n,
		COUNT(*) filter(where psi_90_score is null) as null_count,
		ROUND(AVG(psi_90_score),2) as mean,
		ROUND(PERCENTILE_CONT(0.5) within GROUP(order by psi_90_score)::numeric,2) as median,
		MIN(psi_90_score) as min_value,
		MAX(psi_90_score) as max_value,
		ROUND(STDDEV(psi_90_score),2) as std_dev 
	from hospital_safety.communication_safety_comparison
) as stats
order by case variable
	when 'nurse_comm_score'  then 1
	when 'doctor_comm_score' then 2
	when 'clabsi_sir'        then 3
	when 'cauti_sir'         then 4
	when 'psi_90_score'      then 5
end;


/* 
|variable|n|null_count|mean|median|min_value|max_value|std_dev|
|--------|-|----------|----|------|---------|---------|-------|
|nurse_comm_score|3956|836|79.80|80.00|50|100|6.05|
|doctor_comm_score|3956|836|79.70|79.00|49|100|5.96|
|clabsi_sir|1948|2844|0.589|0.482|0|9.87|0.657|
|cauti_sir|2240|2552|0.500|0.405|0|5.646|0.509|
|psi_90_score|2917|1875|1.00|0.96|0.4|3.16|0.19|
*/

