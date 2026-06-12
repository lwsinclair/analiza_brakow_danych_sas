/* Analiza brakow danych w zmiennych numerycznych po czasie (period).
   Derived from Projekt_Zadanie_1.sas — core missing-data percent analysis.
   Mock data substitutes for projekt.abt_sam_beh_train. */

/* Mock train dataset — replaces libname projekt + data work.train set projekt.abt_sam_beh_train */
data work.train;
  input period act_state_1_CMax_Days;
  datalines;
201901 45
201901 .
201901 30
201901 .
201901 60
201902 20
201902 .
201902 55
201902 10
201902 .
201903 15
201903 35
201903 .
201903 25
201903 50
;
run;

/* Mock valid dataset */
data work.valid;
  input period act_state_1_CMax_Days;
  datalines;
201901 40
201901 .
201901 35
201902 25
201902 .
201902 45
201903 20
201903 .
201903 30
;
run;

/* Opis zmiennych */
proc contents data=work.train out=opis_zmiennych_train noprint;
run;

/* Zmienne numeryczne — varnum included for ORDER BY compatibility */
proc sql noprint;
create table opis_zmiennych_train_num as
select name, varnum
from opis_zmiennych_train
where type = 1
order by varnum;
quit;

/* Ustawienie zmiennych */
%let zmienna = act_state_1_CMax_Days;
%let zmienne_czas = period;

/* N i NMiss w danym okresie */
proc univariate data=work.train noprint;
by &zmienne_czas.;
var &zmienna.;
output out=zmienna_analiza n=N nmiss=NMiss;
run;

/* Przedstawienie procentowe brakow */
data zmienna_analiza;
set zmienna_analiza;
Total = NMiss+N;
PMissing = NMiss / Total;
format PMissing PERCENT8.2;
run;

/* Tabela przedstawiajaca procentowy udzial brakow danych */
proc sql noprint;
create table zmienna_analiza2 as
select &zmienne_czas., PMissing as &zmienna.
from zmienna_analiza
order by &zmienne_czas.;
quit;

proc print data=zmienna_analiza2;
title "Procentowy udzial brakow danych w zmiennej act_state_1_CMax_Days";
run;
