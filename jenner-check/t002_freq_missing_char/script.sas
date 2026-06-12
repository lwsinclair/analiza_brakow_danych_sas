/* Analiza brakow danych w zmiennych znakowych z niestandardowym formatem.
   Derived from Projekt_Zadanie_1.sas — PROC FORMAT + PROC FREQ section.
   Mock data substitutes for projekt.abt_sam_beh_train/valid. */

/* Mock train dataset z zmiennymi znakowymi */
data work.train;
  length app_char_job_code $20
         app_char_marital_status $15
         app_char_home_status $15
         app_char_cars $10;
  input period app_char_job_code $
        app_char_marital_status $
        app_char_home_status $
        app_char_cars $;
  datalines;
201901 engineer single owner two
201901 manager married renter one
201901 . . owner none
201901 analyst divorced tenant one
201901 teacher married . two
201902 engineer . owner two
201902 manager married renter .
201902 . single owner one
201902 analyst married tenant .
201902 teacher . . two
201903 engineer single owner one
201903 . married renter two
201903 analyst . tenant none
201903 teacher divorced . one
201903 manager married owner .
;
run;

/* Mock valid dataset */
data work.valid;
  length app_char_job_code $20
         app_char_marital_status $15
         app_char_home_status $15
         app_char_cars $10;
  input period app_char_job_code $
        app_char_marital_status $
        app_char_home_status $
        app_char_cars $;
  datalines;
201901 engineer single owner two
201901 . married . one
201901 analyst . owner none
201902 teacher married tenant two
201902 . . renter .
201902 manager single owner one
201903 engineer . tenant two
201903 . married owner none
201903 analyst divorced . one
;
run;

/* Format dla brakow danych w zmiennych znakowych */
proc format;
 value $missing_char
              ' ' = 'Missing'
              other = 'Present'
              ;
run;

title 'Missing_char_train';
proc freq data = work.train;
tables app_char_job_code
       app_char_marital_status
       app_char_home_status
       app_char_cars /missing nocum;
format app_char_job_code app_char_marital_status
       app_char_home_status app_char_cars $missing_char.;
run;

title 'Missing_char_valid';
proc freq data = work.valid;
tables app_char_job_code
       app_char_marital_status
       app_char_home_status
       app_char_cars /missing nocum;
format app_char_job_code app_char_marital_status
       app_char_home_status app_char_cars $missing_char.;
run;
