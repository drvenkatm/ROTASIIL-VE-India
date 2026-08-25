
*RIAS & RVEIS study appended dataset analysis codes*

*Check for the following in the dataset before analysis:
1. Lab results merged
2. ⁠All ELISA positives with VP6 positive in Lab remarks are converted to ELISA negative
3. Z scores for anthro are available 
4. ⁠Variable for Wealth Tertile is generated
5. ⁠Vesikari categorisation is done as mentioned in the protocol on Page 26
6. ⁠Replace all after admission rota vaccinations to: rota doses 0/1/2/3 checking the admission dates and rotavaccine dates.
7.Need to recheck the Variables dur_diarrhea_discharge,episodes_diarrhea_discharge,dur_vomit_discharge,episodes_vomit_discharge,high_temp_discharge (if any large numbers or missing values in the variables).
8.We have to check the variable-lab results="stool sample not collected" answers and have to updated in the stool sample "YES" or "NO" variable.
9.For vaccination information available used vaccine card copy variable.(tab site vaccine_card_copy if vaccine_card_copy==1)
10.Number of Rota positive cases check from stool sample collected.(tab2 site elisa_results  if stool_collect==1,row)
11.Number of under5 screened to be calculated has follow-(tab site_code if non_enrollment_reasons!=0) since reason for non_enrollment reason==0.
________________________________________________________________________________________________________________________________________________________________

* COMBINED LOGBOOK DATASET*
*IMPORT THE RVEIS LOGBOOK DATASET*
*SEPARATE RVEIS ENROLLED AND NON ENROLLED CASES IN LOGBOOK DATASET*
keep if enrolled_rveis =="YES"
*save the dataset*
*count 1964*

keep if enrolled_rveis =="NO"
*save the dataset*
*count 1355*

*FETCH THE DATA FROM CRF *
keep  idno dob diarrhea_days_admission diarrhea_episodes_admission blood_stool symptom_dt age_m
*save the dataset*

*MERGE WITH RVEIS ENROLLED LOGBOOK DATASET*
merge 1:1 idno using RVEIS_LOGBOOK_DATA_FROM_CRF_01_05_2024
*APPEND NON ENROLLED LOGBOOK DATASET*
append using RVEIS_1335_NON_ENROLLED_LOG_DATASET_01_05_2024

rename age_m child_age
rename blood_stool blood_in_stools
rename diarrhea_episodes_admission max_epi_diar

* GENDER *
replace gender ="1" if gender =="MALE"
replace gender ="2" if gender =="FEMALE"
replace gender ="" if gender=="-"
destring gender ,replace
tab gender

*RENAME*
rename site site_code
rename location_ward place_of_admission
rename ipno ip_number
rename reason_for_nonenrolled reason_for_non_enrolment

drop lab_non_enrolled
drop remarks
drop _merge
rename enrolled_rveis enrolled

gen consent_given=1
replace consent_given =2 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,CHILD NOT FROM JHARKHAND,,,,"
replace consent_given =2 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,CHILD NOT FROM JHARKHAND,,,,"
replace consent_given =2 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,CHILD NOT FROM JHARKHAND,,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3,"
replace consent_given =2 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,,,,,"
replace consent_given =2 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,,"
replace consent_given =2 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,,BLOOD IN STOOLS,,,"
replace consent_given =2 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,,,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3,"
replace consent_given =2 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,,,,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS"
replace consent_given =2 if reason_for_non_enrolment =="CONSENT WITHDRAWN"

order site_code idno dob child_age gender visit_dt admission_dt admission_diagnosis place_of_admission ip_number reason_for_non_enrolment consent_given symptom_dt max_epi_diar blood_in_stools

*save the updated RVEIS dataset*

*IMPORT THE RIAS DATASET*

*APPEND THE RIAS LOGBOOK DATASET TO RVEIS DATASET*
*import the RIAS dataset*
*append the RVEIS dataset*
*append using "Dataset name"* 
*After append the dataset,run the given logic*
replace enrolled="YES" if enrolled_in_rias_study==1
replace enrolled="NO" if enrolled_in_rias_study==2

*Drop the variable*
drop enrolled_in_rias_study

*After append the dataset remove the mentioned varaible names in the appended dataset*
drop sync_dt
drop address 
drop village_city
drop district
drop state
drop pin_code
drop primary_contact_number
drop secondary_contact_number
drop firstname lastname

*after append the dataset save the updated dataset*
*count is 8105*

*RIAS&RVEIS COMBINED LOGBOOK DATASET COUNT IS 8105*
*Non enrolled reason*

*FAILURE TO SCREEN *
gen non_enrollment_reasons=0 if reason_for_non_enrolment =="Failure to screen" & study=="RVEIS"

*AGE GREATER THAN 60 MONTHS*
replace non_enrollment_reasons=1 if reason_for_non_enrolment=="AGE GREATER THAN 60 MONTHS,,,,,," | reason_for_non_enrolment=="AGE GREATER THAN 60 MONTHS,CONSENT NOT GIVEN,,BLOOD IN STOOLS,,," | reason_for_non_enrolment=="AGE GREATER THAN 60 MONTHS,CONSENT NOT GIVEN,,,,," & study=="RIAS"

*CHILD NOT FROM ROTASIIL STATE*
replace non_enrollment_reasons=2 if reason_for_non_enrolment==",,CHILD NOT FROM ROTASIIL STATE,,,," | reason_for_non_enrolment==",,CHILD NOT FROM ROTASIIL STATE,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,," | reason_for_non_enrolment==",,CHILD NOT FROM ROTASIIL STATE,BLOOD IN STOOLS,,," & study=="RIAS"

replace non_enrollment_reasons=2 if reason_for_non_enrolment ==",,CHILD NOT FROM JHARKHAND,,,,"
replace non_enrollment_reasons=2 if reason_for_non_enrolment ==",,CHILD NOT FROM JHARKHAND,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,," & study=="RVEIS"
replace non_enrollment_reasons=2 if reason_for_non_enrolment ==",,CHILD NOT FROM JHARKHAND,,,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" & study=="RVEIS"
replace non_enrollment_reasons=2 if reason_for_non_enrolment ==",,CHILD NOT FROM JHARKHAND,,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," & study=="RVEIS"
replace non_enrollment_reasons=2 if reason_for_non_enrolment ==",,CHILD NOT FROM JHARKHAND,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" & study=="RVEIS"

*CONSENT NOT GIVEN*
replace non_enrollment_reasons=3 if reason_for_non_enrolment==",CONSENT NOT GIVEN,,,,," | reason_for_non_enrolment==",CONSENT NOT GIVEN,,BLOOD IN STOOLS,,," | reason_for_non_enrolment==",CONSENT NOT GIVEN,CHILD NOT FROM ROTASIIL STATE,BLOOD IN STOOLS,,," | reason_for_non_enrolment==",CONSENT NOT GIVEN,CHILD NOT FROM ROTASIIL STATE,,,," | reason_for_non_enrolment==",CONSENT NOT GIVEN,,,,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" | reason_for_non_enrolment==",CONSENT NOT GIVEN,,,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," | reason_for_non_enrolment==",CONSENT NOT GIVEN,,,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" | reason_for_non_enrolment==",CONSENT NOT GIVEN,,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,," | reason_for_non_enrolment==",CONSENT NOT GIVEN,,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" | reason_for_non_enrolment==",CONSENT NOT GIVEN,,BLOOD IN STOOLS,,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" | reason_for_non_enrolment==",CONSENT NOT GIVEN,,BLOOD IN STOOLS,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," | reason_for_non_enrolment==",CONSENT NOT GIVEN,,BLOOD IN STOOLS,DURATION OF DIARRHEA MORE THAN 7 DAYS ,," | reason_for_non_enrolment==",CONSENT NOT GIVEN,CHILD NOT FROM ROTASIIL STATE,BLOOD IN STOOLS,,," | reason_for_non_enrolment=="CONSENT NOT GIVEN,DURATION SPENT IN OTHER FACILITY MORE THAN 24 HOURS" | reason_for_non_enrolment=="CONSENT NOT GIVEN,MAX NO.OF DIARRHEA EPISODES LESS THAN 3,DURATION SPENT IN OTHER FACILTY MORE THAN 24 HOURS" & study=="RIAS"

replace non_enrollment_reasons=3 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,CHILD NOT FROM JHARKHAND,,,," & study=="RVEIS"
replace non_enrollment_reasons=3 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,CHILD NOT FROM JHARKHAND,,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," & study=="RVEIS"
replace non_enrollment_reasons=3 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,,,,," & study=="RVEIS"
replace non_enrollment_reasons=3 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,," & study=="RVEIS"
replace non_enrollment_reasons=3 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,,BLOOD IN STOOLS,,," & study=="RVEIS"
replace non_enrollment_reasons=3 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,,,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," & study=="RVEIS"
replace non_enrollment_reasons=3 if reason_for_non_enrolment ==",CONSENT NOT GIVEN,,,,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" & study=="RVEIS"
replace non_enrollment_reasons=3 if reason_for_non_enrolment =="CONSENT WITHDRAWN" & study=="RVEIS"

*DURATION OF DIARRHEA MORE THAN 7*
replace non_enrollment_reasons=4 if reason_for_non_enrolment==",,,,DURATION OF DIARRHEA MORE THAN 7 .. " | reason_for_non_enrolment==",,,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,," | reason_for_non_enrolment==",,,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" | reason_for_non_enrolment==",,,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," | reason_for_non_enrolment=="DURATION MORE THAN 7 DAYS,RESIDENT OF NON-ROTASIIL STATE" & study=="RIAS"

*DURATION OF DIARRHEA MORE THAN 7(since diarrhea_days_admission was auto populated variable based on admission_dt & sympdiar_dt considered 31 days in the month,we manually calculated the exact duration of diarrhea based on admission_dt and sympdiar_dt) 
replace non_enrollment_reasons=4 if idno=="TN050199"

replace non_enrollment_reasons=4 if reason_for_non_enrolment ==",,,,DURATION OF DIARRHEA MORE THAN 7 DAYS" & study=="RVEIS"
replace non_enrollment_reasons=4 if reason_for_non_enrolment ==",,,BLOOD IN STOOLS,DURATION OF DIARRHEA MORE THAN 7 DAYS ,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" & study=="RVEIS"
replace non_enrollment_reasons=4 if reason_for_non_enrolment ==",,,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" & study=="RVEIS"
replace non_enrollment_reasons=4 if reason_for_non_enrolment ==",,,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," & study=="RVEIS"
replace non_enrollment_reasons=4 if reason_for_non_enrolment ==",,,BLOOD IN STOOLS,DURATION OF DIARRHEA MORE THAN 7 DAYS ,," & study=="RVEIS"
replace non_enrollment_reasons=4 if reason_for_non_enrolment ==",,,,DURATION OF DIARRHEA MORE THAN 7 DAYS" & study=="RVEIS"
replace non_enrollment_reasons=4 if reason_for_non_enrolment ==",,,,DURATION OF DIARRHEA MORE THAN 7 DAYS ,," & study=="RVEIS"
replace non_enrollment_reasons=4 if reason_for_non_enrolment ==",DURATION OF DIARRHEA MORE THAN 7 DAYS ,," & study=="RVEIS"

*duration of diarrhea morethan one week*(from CRF)
replace non_enrollment_reasons=4 if idno=="JH020265" 

replace non_enrollment_reasons=4 if reason_for_non_enrolment ==",,,,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," & study=="RVEIS"
replace non_enrollment_reasons=4 if reason_for_non_enrolment ==",,,BLOOD IN STOOLS,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," & study=="RVEIS"
replace non_enrollment_reasons=4 if reason_for_non_enrolment =="ACUTE GASTRITIS WITH ONLY VOMITING AND NO DIARRHOEA" & study=="RVEIS"

*MAX NO OF DIARRHEA EPISODES LESS THAN 3*
replace non_enrollment_reasons=5 if reason_for_non_enrolment==",,,,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," & study=="RIAS"

*duration of less than 3 episodes*(this mentioned enrollment id numbers from AGE dataset)
replace non_enrollment_reasons=5 if idno=="JH090017"
replace non_enrollment_reasons=5 if idno=="JH090361"

*BLOOD IN STOOL*
replace non_enrollment_reasons=6 if reason_for_non_enrolment==",,,BLOOD IN STOOLS,,," | reason_for_non_enrolment==",,,BLOOD IN STOOLS,,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" | reason_for_non_enrolment==",,,BLOOD IN STOOLS,,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," | reason_for_non_enrolment==",,,BLOOD IN STOOLS,DURATION OF DIARRHEA MORE THAN 7 DAYS ,," | reason_for_non_enrolment==",,,BLOOD IN STOOLS,DURATION OF DIARRHEA MORE THAN 7 DAYS ,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" | reason_for_non_enrolment==",,,BLOOD IN STOOLS,DURATION OF DIARRHEA MORE THAN 7 DAYS ,MAX NO. OF DIARRHEA EPISODES LESS THAN 3," & study=="RIAS"

replace non_enrollment_reasons=6 if reason_for_non_enrolment ==",,,BLOOD IN STOOLS,,," & study=="RVEIS"
replace non_enrollment_reasons=6 if reason_for_non_enrolment ==",,,BLOOD IN STOOLS,,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" & study=="RVEIS"

*Blood in stool/dysentry (this mentioned enrollment id numbers from AGE dataset)
replace non_enrollment_reasons=6 if (idno=="JH010012" | idno=="JH010017" | idno=="JH010031" | idno=="JH020040" | idno=="JH020042" | idno=="JH050013" | idno=="JH050029" | idno=="JH050036" | idno=="JH080048" | idno=="JH090025" | idno=="JH020052" | idno=="JH020347") & study=="RVEIS"

*DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS*
replace non_enrollment_reasons=7 if reason_for_non_enrolment==",,,,,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" & study=="RIAS"

replace non_enrollment_reasons=7 if reason_for_non_enrolment ==",,,,,,DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS" & study=="RVEIS"

*COUNT 3508+1946=5454*

label define non_enrolled 0"FAILURE TO SCREEN" 1"AGE GREATER THAN 60 MONTHS" 2"CHILD NOT FROM ROTASIIL STATE" 3"CONSENT NOT GIVEN" 4"DURATION OF DIARRHEA MORE THAN 7" 5"MAX NO OF DIARRHEA EPISODES LESS THAN 3" 6"BLOOD IN STOOL" 7"DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS"
label value non_enrollment_reasons  non_enrolled

*FLOWCHART A.
*RIAS & RVEIS APPENED LOGBOOK DATASET* 
*COUNT IS 8105*

*FAILURE TO SCREEN*
count if non_enrollment_reasons==0
drop if non_enrollment_reasons==0

*AGE GREATER THAN 60 MONTHS*
count if non_enrollment_reasons==1
drop if non_enrollment_reasons==1

*CHILD NOT FROM ROTASIIL STATE*
count if non_enrollment_reasons==2
drop if non_enrollment_reasons==2

*CONSENT NOT GIVEN*
count if non_enrollment_reasons==3
drop if non_enrollment_reasons==3

*DURATION OF DIARRHEA MORE THAN 7*
count if non_enrollment_reasons==4
drop if non_enrollment_reasons==4

*MAX NO OF DIARRHEA EPISODES LESS THAN 3*
count if non_enrollment_reasons==5
drop if non_enrollment_reasons==5

*BLOOD IN STOOL*
count if non_enrollment_reasons==6
drop if non_enrollment_reasons==6

*DURATION SPENT IN OTHER FACILITY GREATER THAN 24 HRS*
count if non_enrollment_reasons==7
drop if non_enrollment_reasons==7

*Count*
*RIAS study=3508*
*RVEIS study=1946 and 9 CRF is incomplete so the count is 1937*
*total count is 5445*
______________________________________________________________________________________________________________________________________________________________

*IMPORT THE RVEIS CRF DATASET AND RUN THE BELOW COMMENTS*
*CHANGING THE CODING IN RVEIS DATASET AS PER RIAS DATASET (BEFORE APPEND THE DATASET)*
*VARIABLE NAME*
1.dehydration
2.parent_guardian
3.mother_marital
4.outcome

*Dehydration*
gen dehyd=1 if dehydration==4
replace dehyd=2 if dehydration==2
replace dehyd=3 if dehydration==1
replace dehyd=4 if dehydration==3
drop dehydration
rename dehyd dehydration

*Parent_guardian* 
gen parent_guardian1=1 if parent_guardian==2
replace parent_guardian1=2 if parent_guardian==1
replace parent_guardian1=3 if (parent_guardian==3 | parent_guardian==4)
drop parent_guardian
rename parent_guardian1 parent_guardian

*mothers_marital*
gen mothers_marital1=1 if mothers_marital==2
replace mothers_marital1=2 if mothers_marital==1
replace mothers_marital1=3 if mothers_marital==3
replace mothers_marital1=4 if mothers_marital==4
replace mothers_marital1=5 if mothers_marital==5

*outcome*
gen outcome1=1 if outcome==1
replace outcome1=2 if outcome==3
replace outcome1=3 if outcome==4
replace outcome=4 if outcome==2
replace outcome=9 if outcome==9
drop outcome
rename outcome1 outcome

*Rename the variable*
rename mothers_marital mother_marital
rename med_id ip_number
rename application_dt datacoll_dt
rename opv_booster opv_booster1
rename opv_booster_dt opv_booster1_dt
rename site_code site
rename admission_time admission_tm
rename typhoid_booster1 typhoidbooster
rename typhoid_booster1_dt typhoidbooster_dt

*Gender*
replace gender="1" if gender=="M"
replace gender="2" if gender=="F"
destring gender,replace

*Measles vaccine*
*Measles/mr1 (circle any one)
gen mmr1_mr1_options=.
replace mmr1_mr1_options=1 if measles==1
replace mmr1_mr1_options=2 if mmr1==1
*Measeles/mr1 (Yes/No/Unknown)
gen mmr1_mr1=1 if mmr1_mr1_options==1
replace mmr1_mr1=1 if mmr1_mr1_options==2
*Measeles/mr1 vaccine date
gen mmr1mr1_dt=measles_dt if measles==1
replace mmr1mr1_dt=mmr1_dt if mmr1==1
format %td mmr1mr1_dt

*mmr/mr2 (circle any one)
gen mmr2_mr2_options=.
replace mmr2_mr2_options=1 if mmr2==1
*mmr/mr2 (Yes/No/Unknown)
gen mmr2_mr2=.
replace mmr2_mr2=1 if mmr2==1
*mmr/mr2 vaccine date
gen mmr2_mr2_dt=mmr2_dt if mmr2==1
format %td mmr2_mr2_dt

*Typhoid vaccine*
*Typhoid/ Typhoid TCV (circle any one)*
gen typhoidtcv_option=.
replace typhoidtcv_option=1 if typhoid==1
*Typhoidtcv (Yes/No/Unknown)*
gen typhoidtcv=1 if typhoidtcv_option==1
*typhoidtcv_dt vaccine date*
gen typhoidtcv_dt=typhoid_dt if typhoid==1

drop measles measles_dt mmr1 mmr1_dt mmr2 mmr2_dt typhoid typhoid_dt typhoid_booster2 typhoid_booster2_dt

*Pentavalent dates*
*pentavalent1*
replace pentavalent1=1 if dtwp1==1 & hepb1==1 & hib1==1
replace pentavalent1_dt=dtwp1_dt  if dtwp1==1 & hepb1==1 & hib1==1 & pentavalent1==1 & pentavalent1_dt==.
*pentavalent2*
replace pentavalent2=1 if dtwp2==1 & hepb2==1 & hib2==1
replace pentavalent2_dt=dtwp2_dt  if dtwp2==1 & hepb2==1 & hib2==1 & pentavalent2==1 & pentavalent2_dt==.
*pentavalent3*
replace pentavalent3=1 if dtwp3==1 & hepb3==1 & hib3==1
replace pentavalent3_dt=dtwp3_dt  if dtwp3==1 & hepb3==1 & hib3==1 & pentavalent3==1 & pentavalent3_dt==.

drop dtwp1 dtwp1_dt dtwp2 dtwp2_dt dtwp3 dtwp3_dt hib1 hib1_dt hib2 hib2_dt hib3 hib3_dt hepb1 hepb1_dt hepb2 hepb2_dt hepb3 hepb3_dt

*OPV BOOSTER * 
replace others1_vac_name ="OPV-BOOSTER1" if others1_vac_name =="OPV-BOOSTER"
replace others1_vac_name ="OPV-BOOSTER1" if others1_vac_name =="OPV"
replace others2_vac_name ="OPV-BOOSTER1" if others2_vac_name =="OPV2"
replace others2_vac_name ="OPV-BOOSTER1" if others2_vac_name =="OPV 4TH DOSE"
replace others7_vac_name ="OPV-BOOSTER1" if others7_vac_name =="OPV-4"

replace opv_booster ==1 if others1_vac_name =="OPV-BOOSTER1"
replace opv_booster_dt == others1_dt if others1_vac_name =="OPV-BOOSTER1"
replace opv_booster ==1 if others2_vac_name =="OPV-BOOSTER1"
replace opv_booster_dt == others2_dt if others2_vac_name =="OPV-BOOSTER1"
replace opv_booster ==1 if others7_vac_name =="OPV-BOOSTER1"
replace opv_booster_dt == others7_dt if others7_vac_name =="OPV-BOOSTER1"

replace others_1 =2 if others1_vac_name =="OPV-BOOSTER1"
replace others1_dt =. if others1_vac_name =="OPV-BOOSTER1"
replace others1_vac_name  ="" if others1_vac_name =="OPV-BOOSTER1"
replace others_2 =2 if others2_vac_name =="OPV-BOOSTER1"
replace others2_dt =. if others2_vac_name =="OPV-BOOSTER1"
replace others2_vac_name  ="" if others2_vac_name =="OPV-BOOSTER1"
replace others_7 =2 if others7_vac_name =="OPV-BOOSTER1"
replace others7_dt =. if others7_vac_name =="OPV-BOOSTER1"
replace others7_vac_name  ="" if others7_vac_name =="OPV-BOOSTER1"

*OPV BOOSTER2*
replace others1_vac_name ="OPV-BOOSTER2" if others1_vac_name =="OPV5"
replace others8_vac_name ="OPV-BOOSTER2" if others8_vac_name =="OPV-5"

gen opv_booster2 =1 if others1_vac_name ="OPV-BOOSTER2"
gen opvbooster2_dt = others1_dt if others1_vac_name ="OPV-BOOSTER2"
replace opv_booster2 =1 if others8_vac_name ="OPV-BOOSTER2"
replace opvbooster2_dt = others8_dt if others8_vac_name ="OPV-BOOSTER2"

replace others_1 =2 if others1_vac_name =="OPV-BOOSTER2"
replace others1_dt =. if others1_vac_name =="OPV-BOOSTER2"
replace others1_vac_name  ="" if others1_vac_name =="OPV-BOOSTER2"
replace others_8 =2 if others8_vac_name =="OPV-BOOSTER2"
replace others8_dt =. if others8_vac_name =="OPV-BOOSTER2"
replace others8_vac_name  ="" if others8_vac_name =="OPV-BOOSTER2"

*other vaccine received status*
gen othervac_received=1 if others_1==1
replace othervac_received=2 if others_1==2

*Drop varaibles*
drop interviewer_name blood_stool measles_booster measles_booster_dt discharge_time final_dignosis others_9 others9_vac_name others9_dt others_10 others10_vac_name others10_dt

*Save the RVEIS modification dataset*
________________________________________________________________________________________________________________________________________________________________

*IMPORT THE RIAS CRF DATASET AND RUN THE COMMENTS*

*Other specification*
tostring others_specification,replace

*Vaccinated place*
gen vaccinated_place=""
replace vaccinated_place="1" if health_center!="" & hospital_vaccinated==""
replace vaccinated_place="2" if health_center=="" & hospital_vaccinated!=""
replace vaccinated_place="12" if health_center!="" & hospital_vaccinated!=""
replace vaccinated_place="99" if vaccinated_place==""
destring vaccinated_place,replace
tab vaccinated_place

*Parent guardian*
replace parent_guardian=3 if (parent_guardian==4 | parent_guardian==5)

*Drop varaibles*
drop approx_time state_name site_name firstname lastname address village_city district state pin_code primary_contactnum secondary_contactnum mother_name father_name guardian_name sympdiar_dt stoolcoll_tm sync_date type_of_vaccinecard

*Vaccine source*
*1.(govt+angawadi+mcts)=government card
*2.(private card)=medical/clinic record
*3.verbal=verbal record

gen vaccine_source =1 if govt_vaccard==1 | angan_vaccard==1 | mcts_vaccard==1
replace vaccine_source =2 if private_vaccard==1 & govt_vaccard!=1 &  angan_vaccard!=1 &  mcts_vaccard!=1
replace vaccine_source =3 if verbal_vac==1 & private_vaccard!=1 & govt_vaccard!=1 &  angan_vaccard!=1 &  mcts_vaccard!=1
replace vaccine_source =1 if govt_vaccard==1 & private_vaccard==1 & rv1vaccinename =="ROTASIIL" & rv2vaccinename =="ROTASIIL" & rv3vaccinename =="ROTASIIL" & rv1vaccinename !="" & rv2vaccinename !="" & rv3vaccinename !=""
replace vaccine_source =2 if govt_vaccard==1 & private_vaccard==1 & (rv1vaccinename !="ROTASIIL" | rv2vaccinename !="ROTASIIL" | rv3vaccinename !="ROTASIIL") & rv1vaccinename !="" & rv2vaccinename !="" & rv3vaccinename !=""
replace vaccine_source =2 if govt_vaccard==1 & private_vaccard==1 & (rv1vaccinename !="ROTASIIL" | rv2vaccinename !="ROTASIIL" ) & rv1vaccinename !="" & rv2vaccinename !="" & rv3vaccinename ==""
replace vaccine_source =2 if govt_vaccard==1 & private_vaccard==1 & rv1vaccinename !="ROTASIIL"   & rv1vaccinename !="" & rv2vaccinename =="" & rv3vaccinename ==""
replace vaccine_source=3 if vaccine_card_copy==2 & vaccine_source==.
tab vaccine_source

**** IPV BOOSTER ****
replace others1_vac_name ="IPV-BOOSTER" if others1_vac_name =="IPV BOOSTER"
replace others1_vac_name ="IPV-BOOSTER" if others1_vac_name =="IPV BOOSTER "
replace others1_vac_name ="IPV-BOOSTER" if others1_vac_name =="IPV Booster"
replace others1_vac_name ="IPV-BOOSTER" if others1_vac_name =="IPV Booster "
replace others1_vac_name ="IPV-BOOSTER" if others1_vac_name =="IPV booster  "
replace others2_vac_name ="IPV-BOOSTER" if others2_vac_name =="IPV BOOSTER"
replace others3_vac_name ="IPV-BOOSTER" if others3_vac_name =="IPV BOOSTER"
replace others3_vac_name ="IPV-BOOSTER" if others3_vac_name =="IPV BOOSTER "
replace others3_vac_name ="IPV-BOOSTER" if others3_vac_name =="IPV Booster"
replace others4_vac_name ="IPV-BOOSTER" if others4_vac_name =="IPV BOOSTER"
replace others4_vac_name ="IPV-BOOSTER" if others4_vac_name =="IPV BOOSTER "
replace others4_vac_name ="IPV-BOOSTER" if others4_vac_name =="IPV Booster"
replace others4_vac_name ="IPV-BOOSTER" if others4_vac_name =="IPV Booster "
replace others5_vac_name ="IPV-BOOSTER" if others5_vac_name =="IPV BOOSTER1"
replace others5_vac_name ="IPV-BOOSTER" if others5_vac_name =="IPV Booster"
replace others5_vac_name ="IPV-BOOSTER" if others5_vac_name =="IPV Booster 1"
replace others6_vac_name ="IPV-BOOSTER" if others6_vac_name =="IPV BOOSTER"

gen ipv_booster=1 if others1_vac_name =="IPV-BOOSTER"
gen ipv_booster_dt = others1_dt if others1_vac_name =="IPV-BOOSTER"
replace ipv_booster=1 if others2_vac_name =="IPV-BOOSTER"
replace ipv_booster_dt = others2_dt if others3_vac_name =="IPV-BOOSTER"
replace ipv_booster=1 if others3_vac_name =="IPV-BOOSTER"
replace ipv_booster_dt = others3_dt if others3_vac_name =="IPV-BOOSTER"
replace ipv_booster=1 if others4_vac_name =="IPV-BOOSTER"
replace ipv_booster_dt = others4_dt if others4_vac_name =="IPV-BOOSTER"
replace ipv_booster=1 if others5_vac_name =="IPV-BOOSTER"
replace ipv_booster_dt = others5_dt if others5_vac_name =="IPV-BOOSTER"
replace ipv_booster=1 if others6_vac_name =="IPV-BOOSTER"
replace ipv_booster_dt = others6_dt if others6_vac_name =="IPV-BOOSTER"


replace others_1 =2  if others1_vac_name =="IPV-BOOSTER"
replace others1_dt =. if others1_vac_name =="IPV-BOOSTER"
replace others1_vac_name ="" if others1_vac_name =="IPV-BOOSTER"
replace others_2 =2  if others2_vac_name =="IPV-BOOSTER"
replace others2_dt =. if others2_vac_name =="IPV-BOOSTER"
replace others2_vac_name ="" if others2_vac_name =="IPV-BOOSTER"
replace others_3 =2  if others3_vac_name =="IPV-BOOSTER"
replace others3_dt =. if others3_vac_name =="IPV-BOOSTER"
replace others3_vac_name ="" if others3_vac_name =="IPV-BOOSTER"
replace others_4 =2  if others4_vac_name =="IPV-BOOSTER"
replace others4_dt =. if others4_vac_name =="IPV-BOOSTER"
replace others4_vac_name ="" if others4_vac_name =="IPV-BOOSTER"
replace others_5 =2  if others5_vac_name =="IPV-BOOSTER"
replace others5_dt =. if others5_vac_name =="IPV-BOOSTER"
replace others5_vac_name ="" if others5_vac_name =="IPV-BOOSTER"
replace others_6 =2  if others6_vac_name =="IPV-BOOSTER"
replace others6_dt =. if others6_vac_name =="IPV-BOOSTER"
replace others6_vac_name ="" if others6_vac_name =="IPV-BOOSTER"

**** HEPB BOOSTER ****
replace others1_vac_name ="HEPB-BOOSTER" if others1_vac_name =="Hepatitis B"
replace others1_vac_name ="HEPB-BOOSTER" if others1_vac_name =="Hepatitis b 3 "
replace others1_vac_name ="HEPB-BOOSTER" if others1_vac_name =="Hepatitis B 2"
replace others1_vac_name ="HEPB-BOOSTER" if others1_vac_name =="Hepatitis b3"
replace others2_vac_name ="HEPB-BOOSTER" if others2_vac_name =="Hepatitis B booster "
replace others2_vac_name ="HEPB-BOOSTER" if others2_vac_name =="HEPATITIS B"
replace others2_vac_name ="HEPB-BOOSTER" if others2_vac_name =="HEPB3"
replace others3_vac_name ="HEPB-BOOSTER" if others3_vac_name =="HEPB-3"

gen hepb_booster=1 if others1_vac_name =="HEPB-BOOSTER"
gen hepb_booster_dt = others1_dt if others1_vac_name =="HEPB-BOOSTER"
replace hepb_booster=1 if others2_vac_name =="HEPB-BOOSTER"
replace hepb_booster_dt = others2_dt if others2_vac_name =="HEPB-BOOSTER"
replace hepb_booster=1 if others3_vac_name =="HEPB-BOOSTER"
replace hepb_booster_dt = others3_dt if others3_vac_name =="HEPB-BOOSTER"

replace others_1 =2  if others1_vac_name =="HEPB-BOOSTER"
replace others1_dt =. if others1_vac_name =="HEPB-BOOSTER"
replace others1_vac_name ="" if others1_vac_name =="HEPB-BOOSTER"
replace others_2 =2  if others2_vac_name =="HEPB-BOOSTER"
replace others2_dt =. if others2_vac_name =="HEPB-BOOSTER"
replace others2_vac_name ="" if others2_vac_name =="HEPB-BOOSTER"
replace others_3 =2  if others3_vac_name =="HEPB-BOOSTER"
replace others3_dt =. if others3_vac_name =="HEPB-BOOSTER"
replace others3_vac_name ="" if others3_vac_name =="HEPB-BOOSTER"

**** HIB BOOSTER ****
replace others2_vac_name ="HIB-BOOSTER" if others2_vac_name =="HIB BOOSTER"
replace others3_vac_name ="HIB-BOOSTER" if others3_vac_name =="HIB"
replace others3_vac_name ="HIB-BOOSTER" if others3_vac_name =="Haemophilus influenzae  booster "
replace others4_vac_name ="HIB-BOOSTER" if others4_vac_name =="HIP BOOSTER"
replace others4_vac_name ="HIB-BOOSTER" if others4_vac_name =="Hib booster 1"
replace others5_vac_name ="HIB-BOOSTER" if others5_vac_name =="HIP BOOSTER"
replace others5_vac_name ="HIB-BOOSTER" if others5_vac_name =="Hib booster"
replace others6_vac_name ="HIB-BOOSTER" if others6_vac_name =="HIV BOOSTER1"

gen hib_booster=1 if others2_vac_name =="HIB-BOOSTER"
gen hib_booster_dt = others2_dt if others2_vac_name =="HIB-BOOSTER"
replace hib_booster=1 if others3_vac_name =="HIB-BOOSTER"
replace hib_booster_dt = others3_dt if others3_vac_name =="HIB-BOOSTER"
replace hib_booster=1 if others4_vac_name =="HIB-BOOSTER"
replace hib_booster_dt = others4_dt if others3_vac_name =="HIB-BOOSTER"
replace hib_booster=1 if others5_vac_name =="HIB-BOOSTER"
replace hib_booster_dt = others5_dt if others5_vac_name =="HIB-BOOSTER"
replace hib_booster=1 if others6_vac_name =="HIB-BOOSTER"
replace hib_booster_dt = others6_dt if others6_vac_name =="HIB-BOOSTER"

replace others_2 =2  if others2_vac_name =="HIB-BOOSTER"
replace others2_dt =. if others2_vac_name =="HIB-BOOSTER"
replace others2_vac_name ="" if others2_vac_name =="HIB-BOOSTER"
replace others_3 =2  if others3_vac_name =="HIB-BOOSTER"
replace others3_dt =. if others3_vac_name =="HIB-BOOSTER"
replace others3_vac_name ="" if others3_vac_name =="HIB-BOOSTER"
replace others_4 =2  if others4_vac_name =="HIB-BOOSTER"
replace others4_dt =. if others4_vac_name =="HIB-BOOSTER"
replace others4_vac_name ="" if others4_vac_name =="HIB-BOOSTER"
replace others_5 =2  if others5_vac_name =="HIB-BOOSTER"
replace others5_dt =. if others5_vac_name =="HIB-BOOSTER"
replace others5_vac_name ="" if others5_vac_name =="HIB-BOOSTER"
replace others_6 =2  if others6_vac_name =="HIB-BOOSTER"
replace others6_dt =. if others6_vac_name =="HIB-BOOSTER"
replace others6_vac_name ="" if others6_vac_name =="HIB-BOOSTER"

drop govt_vaccard private_vaccard angan_vaccard mcts_vaccard verbal_vac
replace ipv_booster=2 if ipv_booster==.
replace hepb_booster=2 if hepb_booster==.
replace hib_booster=2 if hib_booster==.
format %td ipv_booster_dt hib_booster_dt hepb_booster_dt

*Before append the dataset keep the variables in the RIAS this created variable also *diar_days_adm_new *vomit_days_adm_new*

_______________________________________________________________________________________________________________________________________________________________

*APPEND THE DATASET*
import the RIAS dataset and append the dataset
append using "dataset name"
*ORDER AFTER MERGING CRF DATASET*
order idno  site datacoll_dt ip_number hospital_name mcts_number  dob child_age gender admission_dt admission_tm treated weight height mid_arm primary_diagnosis dos diarrhea_days_admission diarrhea_episodes_admission vomit vomit_days_admission vomit_episodes_admission ors child_condition sunken_eyes thirst_status skin_turgor dehydration iv_fluids ort fever high_temp urine chronic_condition chronic_specification stool_collect stool_dt vaccinated vaccinated_place  health_center hospital_vaccinated others_specification vaccine_source vaccine_card_copy bcg bcg_dt opv0 opv0_dt hepb0 hepb0_dt   opv1 opv1_dt opv2 opv2_dt opv3 opv3_dt opv_booster1 opvbooster1_dt opv_booster2 opvbooster2_dt pentavalent1 pentavalent1_dt pentavalent2 pentavalent2_dt pentavalent3 pentavalent3_dt ipv1 ipv1_dt ipv2 ipv2_dt ipv3 ipv3_dt ipv_booster ipv_booster_dt  rotavirus1 rv1vaccinename rota1_dt rotavirus2 rv2vaccinename rota2_dt rotavirus3 rv3vaccinename rota3_dt  mmr1_mr1_options mmr1_mr1 mmr1_mr1_dt mmr2_mr2_options mmr2_mr2 mmr2_mr2_dt dtwp_booster1 dtwp_booster1_dt dtwp_booster2 dtwp_booster2_dt hepb_booster hepb_booster_dt hib_booster hib_booster_dt  pcv1 pcv1_dt pcv2 pcv2_dt pcv3 pcv3_dt pcv_booster pcv_booster_dt typhoidtcv_option typhoidtcv typhoidtcv_dt typhoidbooster  typhoidbooster_dt hepa1 hepa1_dt hepa2 hepa2_dt varicella1 varicella1_dt varicella2 varicella2_dt othervac_received others_1 others1_vac_name others1_dt others_2 others2_vac_name others2_dt others_3 others3_vac_name others3_dt others_4 others4_vac_name others4_dt others_5 others5_vac_name others5_dt others_6 others6_vac_name others6_dt others_7 others7_vac_name others7_dt others_8 others8_vac_name others8_dt parent_guardian total_members child_under5 mothers_age motheredu_cat mother_marital fathers_education electricity water_source radio tv fridge mattress cycle motorcycle car mobile_phone computer dur_diarrhea_discharge episodes_diarrhea_discharge dur_vomit_discharge episodes_vomit_discharge high_temp_discharge final_diagnosis_discharge discharge_dt outcome vac_intro_date ageatvacintro vaccine_reconfirm remarks query elisa_results g_type p_type lab_others lab_remarks
__________________________________________________________________________________________________________________________________________________________________
________________________________________________________________________________________________________________________________________________________________

*RIAS & RVEIS APPENDED DATASET 5445 DATASET*
*IMPORT THE DATASET AND RUN THE LOGIC CHECKS*

*After append the RIAS & RVEIS datasets run the below logics*
replace diar_days_adm_new= diarrhea_days_admission if study=="RVEIS"
replace vomit_days_adm_new= vomit_days_admission if study=="RVEIS"

*Generating new variables in the 5445 dataset*

*State code*
gen state_code=substr(site,1,2)
gen study="RIAS" if state_code!="JH"
replace study="RVEIS" if state_code=="JH"

*Study name*
gen study="RIAS" if state_code!="JH"
replace study="RVEIS" if state_code=="JH"

*Age in days*
gen age_d = admission_dt-dob

*Age in months*
gen age_m = int(age_d/30)

*Age in years*
gen age_y = int(age_d/365)

*Age category*
recode age_d (0/364 = 0 "less than 12 months")(365/729 = 1 "12-23 months")(730/1824 = 2 "24-59 months"), gen (agecat)

*New asset variables*
gen radio1 = radio
replace radio1 = 0 if radio !=1
gen tv1 = tv
replace tv1 = 0 if tv!=1
gen fridge1 = fridge
replace fridge1 = 0 if fridge!=1
gen mattress1 = mattress
replace mattress1 = 0 if mattress!=1
gen car1 = car
replace car1 = 0 if car!=1
gen cycle1 = cycle
replace cycle1 = 0 if cycle!=1
gen motorcycle1 = motorcycle
replace motorcycle1 = 0 if motorcycle !=1
gen mobile_phone1 = mobile_phone
replace mobile_phone1 = 0 if mobile_phone!=1
gen computer1 = computer
replace computer1 = 0 if computer!=1

*Socio-economic status*
gen ses= radio1+ tv1+ fridge1+ mattress1+ cycle1+ motorcycle1+ car1+ mobile_phone1+ computer1

*Asset score*
xtile wi= ses, nquantiles(3)
label define wi 1"lower" 2"middle" 3"upper"
label value wi wi

*Vesikari score*
gen diar_dur=1 if diar_days_adm_new>=0 & diar_days_adm_new<=4
replace diar_dur=2 if diar_days_adm_new==5
replace diar_dur=3 if diar_days_adm_new>5

gen diar_epi=1 if diarrhea_episodes_admission<=3
replace diar_epi=2 if diarrhea_episodes_admission>=4 & diarrhea_episodes_admission<=5
replace diar_epi=3 if diarrhea_episodes_admission>5

gen vomit_dur=1 if  vomit_days_adm_new==1
replace vomit_dur=2 if  vomit_days_adm_new==2
replace vomit_dur=3 if  vomit_days_adm_new>=3
replace vomit_dur=0 if  vomit_days_adm_new==0 & vomit_episodes_admission==0
replace vomit_dur=1 if  vomit_days_adm_new==0 & vomit_episodes_admission!=0

gen vomit_epi=0 if vomit_episodes_admission==0 & vomit==2
replace vomit_epi=1 if vomit_episodes_admission==1
replace vomit_epi=2 if vomit_episodes_admission>=2 & vomit_episodes_admission<=4
replace vomit_epi=3 if vomit_episodes_admission>=5

gen treatment=1 if treated==2
replace treatment=2 if treated==1

*CHANGING THE CODING IN RVEIS DATASET AS PER RIAS DATA DICTIONARY (BEFORE APPEND THE DATASET)* 
*New dehydration code*27-04-2024
gen dehydration_new=3 if (child_condition==3 & sunken_eyes==1) | (child_condition==3 & thirst_status==3) | (child_condition==3 & skin_turgor==3) | (sunken_eyes==1 & thirst_status==3) | (sunken_eyes==1 & skin_turgor==3) | (thirst_status==3 & skin_turgor==3)
replace dehydration_new=2 if (child_condition==2 & sunken_eyes==1) | (child_condition==2 & thirst_status==2) | (child_condition==2 & skin_turgor==2) | (sunken_eyes==1 & thirst_status==2) | (sunken_eyes==1 & skin_turgor==2) | (thirst_status==2 & skin_turgor==2)
replace dehydration_new=1 if dehydration_new==.

gen vesi_temp=0 if high_temp<37.1
replace vesi_temp=1 if high_temp>=37.1 & high_temp<=38.4
replace vesi_temp=2 if high_temp>=38.5 & high_temp<39.0
replace vesi_temp=3 if high_temp>=39.0 & high_temp<50
replace vesi_temp=0 if (high_temp==0 | high_temp==.)

gen vesikari= diar_dur + diar_epi + vomit_dur + vomit_epi + treatment + dehydration_new + vesi_temp

recode vesikari (0/6 = 1 "mild")(7/10 = 2 "moderate")(11/14 = 3 "severe")(15/20 = 4 "very severe"), gen (vesikari_cat)

*Stunting*
destring whz haz waz muacz,replace
gen stunting = 1 if haz >=-2
replace stunting = 2 if haz <-2 & haz >=-3
replace stunting = 3 if haz <-3
label define stunting 1"no stunting" 2"moderate stunting" 3"severe stunting"
label value stunting stunting

*Binary stunting variable*
recode stunting (1 = 0 "no stunting")(2/3 = 1 "stunting present"), gen (stuntcat)

*Wasting*
gen wasting = 1 if whz>=-2
replace wasting = 2 if whz<-2 & whz>=-3
replace wasting = 3 if whz<-3
label define wasting 1"no wasting" 2"moderate wasting" 3"severe wasting"
label value wasting wasting

*Binary wasting variable*
recode wasting (1 = 0 "wasting absent")(2/3 = 1 "wasting present"), gen (wastecat)

*Malnourishment by MUAC*
gen malnourish = 1 if muacz >=-2
replace malnourish = 2 if muacz <-2 & muacz >=-3
replace malnourish = 3 if muacz <-3
label define malnourish 1"no malnourishment" 2"moderate malnourishment" 3"severe malnourishment"
label value malnourish malnourish

*Binary malnourishment variable*
recode malnourish  (1 = 0 "no malnourishment")(2/3 = 1 "malnourishment present"), gen (malcat)

*Assign values to 'underweight' based on Z-score ranges
gen underweight = .
replace underweight = 1 if waz  >= -2
replace underweight = 2 if waz < -2 & waz >= -3
replace underweight = 3 if waz < -3
label define underweight 1 "No Underweight" 2 "Moderate Underweight" 3 "Severe Underweight"
label values underweight underweight

*Binary underweight variable*
recode underweight  (1= 0 "underweight absent")(2/3 = 1 "underweight present"), gen (underweight_cat)

*Water source*
recode water_source (1=1 "tap to house") (2=2 "community tap") (3/5=3 "any kind of well"),gen (water_newcat)

gen water_new=0 if (water_source==1 | water_source==2 | water_source==3)
replace water_new=1 if (water_source==4 | water_source==5)
tab water_new

*Duration of hospital stay*
gen hosp_stay=discharge_dt-admission_dt

*VP6 NEGATIVE*
replace elisa_results="NEG" if lab_others=="VP6 NEGATIVE"
replace elisa_results="NEG" if lab_others=="VP6 negative"

*generating elisa binary variable*
gen elisa=1 if elisa_results=="POS"
replace elisa=0 if elisa_results=="NEG"

*Rotavirus doses*
gen rota_doses = .
replace rota_doses = 1 if rotavirus1 ==1 & rota1_dt!=. & rotavirus2  !=1 & rotavirus3  !=1 & vaccinated==1
replace rota_doses = 2 if rotavirus1 ==1 & rota1_dt!=. & rotavirus2  ==1 & rota2_dt !=. & rotavirus3  !=1 & vaccinated==1
replace rota_doses = 3 if rotavirus1 ==1 & rota1_dt!=. & rotavirus2  ==1 & rota2_dt !=. & rotavirus3  ==1 & rota3_dt !=. & vaccinated==1
replace rota_doses = 0 if vaccinated!=1
replace rota_doses = 0 if rotavirus1 !=1 & rotavirus2  !=1 & rotavirus3  !=1

*Hospital type*
gen hosp = 2 if study=="RIAS"
replace hosp = 1 if site == "KL01" | site == "KL02" | site == "KA04" | site == "MH01" | site == "MH07" | site == "GJ01" | site == "GJ02" | site == "GJ03" | site == "GJ04" | site == "OR01" | site == "OR02" | site == "TN05"
replace hosp = 2 if study=="RVEIS"
replace hosp = 1 if site == "JH01" | site == "JH07" | site == "JH08"
label define hosp 1"govt" 2"private"
label value hosp hosp

*RVV received after admission*
gen rvv1_after_adm=rota1_dt-admission_dt
gen rvv2_after_adm=rota2_dt-admission_dt
gen rvv3_after_adm=rota3_dt-admission_dt
list idno admission_dt rota1_dt rvv1_after_adm   if rvv1_after_adm>0 & rvv1_after_adm!=.
replace rota_doses=0 if rvv1_after_adm>0 & rvv1_after_adm!=.
list idno admission_dt rota2_dt rvv2_after_adm   if rvv2_after_adm>0 & rvv2_after_adm!=.
replace rota_doses=1 if rvv2_after_adm>0 & rvv2_after_adm!=.
list idno admission_dt rota3_dt rvv3_after_adm   if rvv3_after_adm>0 & rvv3_after_adm!=.
replace rota_doses=2 if rvv3_after_adm>0 & rvv3_after_adm!=.
replace rota_doses=1 if (rvv2_after_adm>0 & rvv2_after_adm!=.) & rvv3_after_adm>0 & rota3_dt!=.
replace rota_doses=0 if (rvv1_after_adm>0 & rvv1_after_adm!=.) & rvv2_after_adm>0 & rota2_dt!=.

*less than 14 days between RVV doses and admission dates*(rvv doses before admisson dates)
gen rota1_14day=admission_dt-rota1_dt
gen rota2_14day=admission_dt-rota2_dt
gen rota3_14day=admission_dt-rota3_dt

*Other than Rotasiil variable*
gen rotasiil = .
replace rotasiil = 1 if rota_doses ==1 & rv1vaccinename == "ROTASIIL" & rota_doses!=0
replace rotasiil = 1 if rota_doses ==2 & rv1vaccinename == "ROTASIIL" & rv2vaccinename == "ROTASIIL" 
replace rotasiil = 1 if rota_doses ==3 & rv1vaccinename == "ROTASIIL" & rv2vaccinename == "ROTASIIL" & rv3vaccinename  == "ROTASIIL" 
replace rotasiil = 0 if rv1vaccinename == "" & rv2vaccinename == "" & rv3vaccinename =="" & rv1vaccinename!="ROTASIIL"
replace rotasiil = 0 if rv1vaccinename == "ROTASIIL" & rota_doses==0
replace rotasiil = 2 if rotasiil == .
label define rotasiil 0"unvaccinated" 1"rotasiil" 2"othervaccine"
label value rotasiil rotasiil

*Motheredu cat*
recode mothers_education (1/3=1 "secondary edu") (4/5=2 "above secondary edu") (9=1 "secondary edu"),gen (motheredu_cat)

*generating genotypes from gtpe and ptype**
egen geno = concat(g_type p_type)
replace geno="." if geno==""
replace geno= "." if geno=="UTUT"
replace geno= "." if geno=="UT UT"
gen g2p4=1 if geno=="G2P4"
replace g2p4=0 if elisa==0
gen g1p8=1 if geno=="G1P8"
replace g1p8=0 if elisa==0
gen g3p8=1 if geno=="G3P8"
replace g3p8=0 if elisa==0
gen g1p6=1 if geno=="G1P6"
replace g1p6=0 if elisa==0

gen genotype=1 if geno=="G2P4"
replace genotype=2 if geno=="G1P8"
replace genotype=3 if geno=="G3P8"
replace genotype=4 if geno=="G1P6"

recode genotype (1=1 "G2P4") (2=2 "G1P8") (3=3 "G3P8") (4=4 "G1P6"),gen (genotype1)

*Mixed geno types variable*
gen mixed = 0
replace mixed = 1 if strmatch(geno, "*+*")
replace mixed = . if geno == ""
tab mixed,miss

gen agediff_days_r1=rota1_dt-dob
gen age_wk_r1=int(agediff_days_r1/7)

gen agediff_days_r2=rota2_dt-dob
gen age_wk_r2=int(agediff_days_r2/7)

gen agediff_days_r3=rota3_dt-dob
gen age_wk_r3=int(agediff_days_r3/7)

*Geno graph*
gen geno_graph=g_type+p_type
replace geno_graph="Mixed" if strmatch(geno_graph,"*+*")

gen g_type_graph=g_type
replace g_type_graph="Mixed" if strmatch(g_type,"*+*")

gen p_type_graph=p_type
replace p_type_graph="Mixed" if strmatch(p_type,"*+*")

*Rota vaccine any dose rotasiil status*
gen rota_any=.
replace rota_any=1 if (rota_doses==1 | rota_doses==2 | rota_doses==3) & (rv1=="ROTASIIL") | (rv1=="ROTASIIL" & rv2=="ROTASIIL") | (rv1=="ROTASIIL" & rv2=="ROTASIIL" & rv3=="ROTASIIL")
replace rota_any=0 if rota_doses==0
tab rota_any

*Rota vaccine any dose rotavaccine all brand status*
gen rota_anybrand=0 if rota_doses==0
replace rota_anybrand=1 if rota_doses!=0
_______________________________________________________________________________________________________________________________________________________________________________

*TABLE A1.EPIDEMIOLOGY OF DIARRHEA IN UNDER-5 CHILDREN ENROLLED WITH AVAILABLE DATA* (N=5445)

*Age category*
tab agecat1

*Gender*
tab gender

*wi*
tab wi

*Rotavirus doses*
tab rota_doses

*vesikari status*
tab vesikari_cat

*elisa results*
tab elisa_results if elisa_results!="-"

*Stunting
tab stunting

*Malnourish*
tab malnourish

*Wasting*
tab wasting

*Mother education*
tab motheredu_cat if motheredu_cat!=9

*Father Education*
tab fathers_education if fathers_education!=9

*Outcome*
tab outcome
___________________________________________________________________________________________________________________________________________________________

*FLOW CHART B.VACCINE EFFECTIVENESS OF COMPLETED SERIES AGAINST SEVER HOSPITALIZATION*

*Age morethan 23 months*
drop if agecat1==2

*Stool sample not available*
drop if stool_collect==2
drop if stool_collect==1 & elisa_results=="-"

*Vaccination status unknown*
drop if vaccinated==9

*Vaccination card not available*
drop if vaccine_card_copy==2

*Vesikari score missing or not available*
drop if vesikari_cat==.

*Children who received one or two doses*
drop if (rota_doses==1 | rota_doses==2)

*Children aged >6 weeks at the time of vaccine introdution*
drop if ageatvacintro>=42

*other rotavaccine brand*
drop if rotasiil==2 & rota_doses!=0

*less than 14 days between RVV doses and admission dates*
list idno admission_dt rota3_dt rota3_14day  if rota3_14day<=14
drop if rota3_14day<=14 & rota_doses==3 

*Vesikari score*
drop if vesikari<=6

*Children age less than or equal to 112 days (age in eligible to receive all three doses at the time of enrollment)*
drop if age_d<=112

*Count is 2243 *

*TABLE B2.COMPARISON OF INDEPENDENT VARIABLES BETWEEN CASES AND CONTROLS FOR COMPLETED SERIES*

*Age group*
tab2 agecat1 elisa,col chi exa

*Gender*
tab2 gender elisa,col chi exa

*wi*
tab2 wi elisa,col chi exa

*Vaccination status*
tab2 rota_doses elisa,col chi exa

*Duration of hospital stay*
by elisa, sort: sum hosp_stay, det
ranksum hosp_stay,by (elisa_results)

*Vesikari*
by elisa, sort: sum vesikari, det
ranksum vesikari,by (elisa_results)

*Severity of diarrhea*
tab2 vesikari_cat  elisa,col chi exa

*Final outcome*
tab2 outcome  elisa,col chi exa

*Stunting
tab2 stunting  elisa,col chi exa

*Malnourish*
tab2 malnourish elisa,col chi exa

*Wasting*
tab2 wasting elisa,col chi exa

*Mother education*
tab2 mothers_education  elisa if mothers_education!=9,col chi exa
by hosp, sort: tab2 mothers_education elisa if mothers_education!=9, col chi exa

*Father education*
tab2 fathers_education elisa if fathers_education!=9,col chi exa
by hosp, sort: tab2 fathers_education elisa if fathers_education!=9, col chi exa

*Mothers age*
by elisa, sort: sum mothers_age if mothers_age!=99, det
ranksum mothers_age if mothers_age!=99,by (elisa_results)

*Marital status*
tab2 mother_marital elisa,col chi exa

*Water source*
tab2 water_newcat elisa,col chi exa

*Median number of people living in the same household*
by elisa, sort: sum total_members, det
ranksum total_members,by (elisa_results)

*Median number of children living in the same household*
by elisa, sort: sum child_under5, det
ranksum child_under5,by (elisa_results)

*Table B VE for completed series against moderate & severe diarhea*
*OVER ALL*
tab2 rota_doses elisa,col
logistic elisa i.rota_doses
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new

*16 WEEKS TO <6 MONTHS*
tab2 rota_doses elisa if child_age1<6 ,col
logistic elisa i.rota_doses if  child_age1<6
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if  child_age1<6

*16 WEEKS TO <=11 MONTHS*
tab2 rota_doses elisa if child_age1<=11 ,col
logistic elisa i.rota_doses if  child_age1<=11
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if  child_age1<=11

*6-11 MONTHS*
tab2 rota_doses elisa if child_age1>=6 & child_age1<=11 ,col
logistic elisa i.rota_doses if child_age1>=6 & child_age1<=11
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if child_age1>=6 & child_age1<=11

*12-23 MONTHS*
tab2 rota_doses elisa if child_age1>=12 & child_age1<=23 ,col
logistic elisa i.rota_doses if child_age1>=12 & child_age1<=23  
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if child_age1>=12 & child_age1<=23

*6-23 MONTHS*
tab2 rota_doses elisa if child_age1>=6 & child_age1<=23 ,col
logistic elisa i.rota_doses if child_age1>=6 & child_age1<=23  
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if child_age1>=6 & child_age1<=23

*VESIKARI*MODERATE
tab2 rota_doses elisa if (vesikari>=7 & vesikari<=10),col
logistic elisa i.rota_doses if (vesikari>=7 & vesikari<=10)
logistic elisa i.rota_doses i.child_age1 i.motheredu_cat i.stuntcat i.water_new if (vesikari>=7 & vesikari<=10)

*VESIKARI*SEVERE & VERY SEVERE
tab2 rota_doses elisa if (vesikari>=11 & vesikari<=20),col
logistic elisa i.rota_doses if (vesikari>=11 & vesikari<=20)
logistic elisa i.rota_doses i.child_age1 i.motheredu_cat i.stuntcat i.water_new if (vesikari>=11 & vesikari<=20)
_____________________________________________________________________________________________________

*FLOWCHART C.PARITIAL SERIES AGANIST SEVERE HOSPITIALIZATION*

*import the CRF dataset for "5445" after run the logic checks*

*Age category*
drop if agecat1==2

*Stool sample not available*
drop if stool_collect==2
drop if stool_collect==1 & elisa_results=="-"

*Vaccination status unknown*
drop if vaccinated==9

*Vaccination card not available*
drop if vaccine_card_copy==2

*Vesikari score missing or not available*
drop if vesikari_cat==.

**Children who received all three doses*
tab rota_doses
drop if rota_doses==3

*Children aged >6 weeks at the time of vaccine introdution*
drop if ageatvacintro>=42

*other rotavaccine brand*
drop if rotasiil==2 & rota_doses!=0

*less than 14 days between RVV doses and admission dates*(rvv doses before admisson dates)
list idno admission_dt rota1_dt rota1_14day  if rota1_14day<=14
list idno admission_dt rota2_dt rota2_14day  if rota2_14day<=14
drop if rota1_14day<=14 & rota_doses==1
drop if rota2_14day<=14 & rota_doses==2

*Vesikari score*
drop if vesikari<=6

*Children age less than or equal to 84 days (age in eligible to receive first & second dose at the time of enrollment)*
drop if age_d<=84

*count is 659*

*TABLE C1.BASELINE CHARACTERISTICS OF THE AGE ELIGIBLE CHILDREAN FOR PARTIAL SERIES*

*Age group*
tab agecat1

*Gender*
tab gender

*wi*
tab wi

*Vesikari score*
tab vesikari_cat

*Vaccination status*
tab rota_doses

*Final outcome*
tab outcome

*TABLE C2.COMPARISON OF INDEPENDENT VARIABLES BETWEEN CASES AND CONTROLS FOR PARTIAL SERIES OF VACCINATION*

*Age group*
tab2 agecat1 elisa,col chi exa

*Gender*
tab2 gender elisa,col chi exa

*wi*
tab2 wi elisa,col chi exa

*Rota doses*
tab2 rota_doses  elisa,col chi exa

*Outcome*
tab2 outcome  elisa,col chi exa

*Stunting
tab2 stunting  elisa,col chi exa

*Malnourish*
tab2 malnourish elisa,col chi exa

*Wasting*
tab2 wasting elisa,col chi exa

*Mother education*
tab2 mothers_education  elisa if mothers_education!=9,col chi exa
by hosp, sort: tab2 mothers_education elisa if mothers_education!=9, col chi exa

*Father education*
tab2 fathers_education elisa if fathers_education!=9,col chi exa
by hosp, sort: tab2 fathers_education elisa if fathers_education!=9, col chi exa

*Mothers age*
by elisa, sort: sum mothers_age, det
ranksum mothers_age,by (elisa_results)

*Marital status*
tab2 mother_marital elisa,col chi exa

*Water source*
tab2 water_newcat elisa,col chi exa

*Median number of people living in the same household*
by elisa, sort: sum total_members, det
ranksum total_members,by (elisa_results)

*Median number of children living in the same household*
by elisa, sort: sum child_under5, det
ranksum child_under5,by (elisa_results)

*Table C VE for partial doses against moderate & severe diarhea*

*OVER ALL*
tab2 rota_doses elisa,col
logistic elisa i.rota_doses
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new

*12 WEEKS TO <6 MONTHS*
tab2 rota_doses elisa if child_age1<6,col
logistic elisa i.rota_doses if  child_age1<6
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if  child_age1<6

*12 WEEKS TO <=11 MONTHS*
tab2 rota_doses elisa if child_age1<=11 ,col
logistic elisa i.rota_doses if  child_age1<=11
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if  child_age1<=11

*6-11 MONTHS*
tab2 rota_doses elisa if child_age1>=6 & child_age1<=11 ,col
logistic elisa i.rota_doses if child_age1>=6 & child_age1<=11
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if child_age1>=6 & child_age1<=11

*12-23 MONTHS*
tab2 rota_doses elisa if child_age1>=12 & child_age1<=23 ,col
logistic elisa i.rota_doses if child_age1>=12 & child_age1<=23  
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if child_age1>=12 & child_age1<=23

*6-23 MONTHS*
tab2 rota_doses elisa if child_age1>=6 & child_age1<=23 ,col
logistic elisa i.rota_doses if child_age1>=6 & child_age1<=23  
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if child_age1>=6 & child_age1<=23

*VESIKARI*MODERATE
tab2 rota_doses elisa if (vesikari>=7 & vesikari<=10),col
logistic elisa i.rota_doses if (vesikari>=7 & vesikari<=10)
logistic elisa i.rota_doses i.child_age1 i.motheredu_cat i.stuntcat i.water_new if (vesikari>=7 & vesikari<=10)

*VESIKARI*SEVERE & VERY SEVERE
tab2 rota_doses elisa if (vesikari>=11 & vesikari<=20),col
logistic elisa i.rota_doses if (vesikari>=11 & vesikari<=20)
logistic elisa i.rota_doses i.child_age1 i.motheredu_cat i.stuntcat i.water_new if (vesikari>=11 & vesikari<=20)

*Table S6. Vaccine effectiveness for partial series of ROTASIIL® against specific genotypes in children admitted with moderate and severe AGE (N=648)*  

*geno type data is not available*
drop if elisa_results=="POS" & g_type=="" & p_type==""
drop if g_type=="UT" & p_type=="UT" & elisa==0
drop if lab_remarks=="INSUFFICIENT SAMPLE TO PROCESS GENOTYPING"
drop if lab_remarks=="Insufficient sample to process genotyping"
drop if lab_remarks=="insufficient sample to process genotyping"
drop if lab_remarks=="Insufficient sample to process Genotyping"

*Count is 648*

*G3P8*
tab2 rota_doses elisa if (g3p8==1 | elisa==0),col
logistic elisa i.rota_doses if (g3p8==1 | elisa==0)
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if (g3p8==1 | elisa==0)

*G2P4*
tab2 rota_doses elisa if (g2p4==1 | elisa==0),col
logistic elisa i.rota_doses if (g2p4==1 | elisa==0)
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if (g2p4==1 | elisa==0)

*G1P8*
tab2 rota_doses elisa if (g1p8==1 | elisa==0),col
logistic elisa i.rota_doses if (g1p8==1 | elisa==0)
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if (g1p8==1 | elisa==0)
________________________________________________________________________________________________________________

*FLOWCHART E.VACCINE EFFECTIVENESS FOR ANY DOSES FOR AGE ELIGIBLE CHILDREN WITH SEVERE DIARRHEA AGAINST GENOTYPES*

*Age morethan 23 months*
drop if agecat1==2

*Stool sample not available*
drop if stool_collect==2
drop if stool_collect==1 & elisa_results=="-"

*Vaccination status unknown*
drop if vaccinated==9

*Vaccination card not available*
drop if vaccine_card_copy==2

*Vesikari score missing or not available*
drop if vesikari_cat==.

*Children who received partial doses of RVV*
drop if (rota_doses==1 | rota_doses==2)

*Children aged >=6 weeks at the time of vaccine introdution*
drop if ageatvacintro>=42

*other rotavaccine brand*
drop if rotasiil==2 & rota_doses!=0

*less than 14 days between RVV doses and admission dates*
list idno admission_dt rota3_dt rota3_14day  if rota3_14day<=14
drop if rota1_14day<=14 & rota_doses==1
drop if rota2_14day<=14 & rota_doses==2
drop if rota3_14day<=14 & rota_doses==3 

*Vesikari score*
drop if vesikari<=6

*Children age less than or equal to 112 days (age in eligible to receive all three doses at the time of enrollment)*
drop if age_d<=112

*geno type data is not available*
drop if elisa_results=="POS" & g_type=="" & p_type==""
drop if g_type=="UT" & p_type=="UT" & elisa==0
drop if lab_remarks=="INSUFFICIENT SAMPLE TO PROCESS GENOTYPING"
drop if lab_remarks=="Insufficient sample to process genotyping"
drop if lab_remarks=="insufficient sample to process genotyping"
drop if lab_remarks=="Insufficient sample to process Genotyping"

*G3P8*
tab2 rota_doses elisa if (g3p8==1 | elisa==0),col
logistic elisa i.rota_doses if (g3p8==1 | elisa==0)
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if (g3p8==1 | elisa==0)

*G2P4*
tab2 rota_doses elisa if (g2p4==1 | elisa==0),col
logistic elisa i.rota_doses if (g2p4==1 | elisa==0)
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if (g2p4==1 | elisa==0)

*G1P8*
tab2 rota_doses elisa if (g1p8==1 | elisa==0),col
logistic elisa i.rota_doses if (g1p8==1 | elisa==0)
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new if (g1p8==1 | elisa==0)
____________________________________________________________________________________________________________________________________________________________

*FLOWCHART F.VACCINE EFFECTIVENESS OF ANY DOSES AGAINST HOSPITALIZATION OF ANY SEVERITY*

*import the CRF dataset for "5445" after run the logic checks*

*Age morethan 23 months*
drop if agecat1==2

*Stool sample not available*
drop if stool_collect==2
drop if stool_collect==1 & elisa_results=="-"

*Vaccination status unknown*
drop if vaccinated==9

*Vaccination card not available*
drop if vaccine_card_copy==2

*Vesikari score missing or not available*
drop if vesikari_cat==.

*Children aged >6 weeks at the time of vaccine introdution*
drop if ageatvacintro>=42

*other rotavaccine brand*
drop if rotasiil==2 & rota_doses!=0

*less than 14 days between RVV doses and admission dates*
list idno admission_dt rota1_dt rota1_14day  if rota1_14day<=14
list idno admission_dt rota2_dt rota2_14day  if rota2_14day<=14
list idno admission_dt rota3_dt rota3_14day  if rota3_14day<=14
drop if rota1_14day<=14 & rota_doses==1
drop if rota2_14day<=14 & rota_doses==2
drop if rota3_14day<=14 & rota_doses==3

*Children age less than or equal to 56 days (age in eligible to receive first dose at the time of enrollment)*
drop if age_d<=56

*Count is 2927*

*OVER ALL*
tab2 rota_any elisa,col
logistic elisa i.rota_any
logistic elisa i.rota_any i.child_age1  i.motheredu_cat i.stuntcat i.water_new

*8 WEEKS TO <6 MONTHS*
tab2 rota_any elisa if child_age1<6 ,col
logistic elisa i.rota_any if  child_age1<6
logistic elisa i.rota_any i.child_age1  i.motheredu_cat i.stuntcat i.water_new if  child_age1<6

*8 WEEKS TO <=11 MONTHS*
tab2 rota_any elisa if child_age1<=11 ,col
logistic elisa i.rota_any if  child_age1<=11
logistic elisa i.rota_any i.child_age1  i.motheredu_cat i.stuntcat i.water_new if  child_age1<=11

*6-11 MONTHS*
tab2 rota_any elisa if child_age1>=6 & child_age1<=11 ,col
logistic elisa i.rota_any if child_age1>=6 & child_age1<=11
logistic elisa i.rota_any i.child_age1  i.motheredu_cat i.stuntcat i.water_new if child_age1>=6 & child_age1<=11

*12-23 MONTHS*
tab2 rota_any elisa if child_age1>=12 & child_age1<=23 ,col
logistic elisa i.rota_any if child_age1>=12 & child_age1<=23  
logistic elisa i.rota_any i.child_age1  i.motheredu_cat i.stuntcat i.water_new if child_age1>=12 & child_age1<=23

*6-23 MONTHS*
tab2 rota_any elisa if child_age1>=6 & child_age1<=23 ,col
logistic elisa i.rota_any if child_age1>=6 & child_age1<=23  
logistic elisa i.rota_any i.child_age1  i.motheredu_cat i.stuntcat i.water_new if child_age1>=6 & child_age1<=23
________________________________________________________________________________________________________________________________________________________________

*Table S8:Sensitivity analysis of ROTASIIL® vaccine effectiveness for completed series against moderate and severe diarrhea adjusting for study*

gen study1=0 if study=="RIAS"
replace study1=1 if study=="RVEIS"

*3-23 months*
tab2 rota_doses elisa,col
logistic elisa i.rota_doses
logistic elisa i.rota_doses i.child_age1  i.motheredu_cat i.stuntcat i.water_new i.study1 

*VESIKARI*MODERATE
tab2 rota_doses elisa if (vesikari>=7 & vesikari<=10),col
logistic elisa i.rota_doses if (vesikari>=7 & vesikari<=10)
logistic elisa i.rota_doses i.child_age1 i.motheredu_cat i.stuntcat i.water_new i.study1  if (vesikari>=7 & vesikari<=10)

*VESIKARI*SEVERE & VERY SEVERE
tab2 rota_doses elisa if (vesikari>=11 & vesikari<=20),col
logistic elisa i.rota_doses if (vesikari>=11 & vesikari<=20)
logistic elisa i.rota_doses i.child_age1 i.motheredu_cat i.stuntcat i.water_new i.study1  if (vesikari>=11 & vesikari<=20)



















































