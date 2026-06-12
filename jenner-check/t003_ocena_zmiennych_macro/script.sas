/* Makro OcenaZmiennych z Projekt_Zadanie_1.sas — iteruje po wszystkich zmiennych
   numerycznych i oblicza procentowy udzial brakow danych w obu zbiorach.
   Mock data zastepuje projekt.abt_sam_beh_train/valid. */

/* Mock train dataset z kilkoma zmiennymi numerycznymi i brakujacymi wartosciami */
data work.train;
  input period var1 var2 var3;
  datalines;
201901 10 .  30
201901 .  20 40
201901 15 25 .
201901 20 .  50
201901 .  30 60
201902 12 .  35
201902 18 22 .
201902 .  28 45
201902 25 35 .
201902 30 .  55
201903 .  18 28
201903 22 .  38
201903 28 30 .
201903 35 38 48
201903 .  42 .
;
run;

/* Mock valid dataset */
data work.valid;
  input period var1 var2 var3;
  datalines;
201901 11 .  32
201901 .  21 42
201901 16 26 .
201902 13 .  36
201902 .  23 46
201902 19 29 .
201903 .  19 29
201903 23 .  39
201903 29 31 .
;
run;

/* Opis zmiennych */
proc contents data=work.train out=opis_zmiennych_train noprint;
run;

/* Lista zmiennych numerycznych */
proc sql noprint;
create table opis_zmiennych_train_num as
select name, varnum
from opis_zmiennych_train
where type = 1
order by varnum;
quit;

/* Okresy */
%let zmienne_czas = period;

proc sql noprint;
create table zmienna_czas as
select distinct &zmienne_czas.
from work.train
order by &zmienne_czas.;
quit;

/* Liczba zmiennych do iteracji */
data opis_zm_train_num_rap;
length nr 8.;
set opis_zmiennych_train_num;
nr = _N_;
run;

proc sql noprint;
select count(*) into :max_nr
from opis_zm_train_num_rap;
quit;

/* Makro OcenaZmiennych — dla kazdej zmiennej numerycznej oblicza % brakow */
%macro OcenaZmiennych();

%let zmienne_czas = period;

%do nr=1 %to &max_nr.;

data _null_;
set opis_zm_train_num_rap;
call symputx('zmienna', name);
where nr = &nr.;
run;

%put ~~~~ &nr. ~~ NAME: &zmienna. ~~~~;

proc univariate data=work.train noprint;
by &zmienne_czas.;
var &zmienna.;
output out=analiza_train n=N nmiss=NMiss;
run;

data analiza_train;
set analiza_train;
PMissing = NMiss / (NMiss+N);
format PMissing PERCENT8.2;
run;

proc sql noprint;
create table analiza_train_kol as
select &zmienne_czas., PMissing as TRAIN_&zmienna.
from analiza_train
order by &zmienne_czas.;
quit;

proc univariate data=work.valid noprint;
by &zmienne_czas.;
var &zmienna.;
output out=analiza_valid n=N nmiss=NMiss;
run;

data analiza_valid;
set analiza_valid;
PMissing = NMiss / (NMiss+N);
format PMissing PERCENT8.2;
run;

proc sql noprint;
create table analiza_valid_kol as
select &zmienne_czas., PMissing as VALID_&zmienna.
from analiza_valid
order by &zmienne_czas.;
quit;

data analiza_train;
merge zmienna_czas(in=a) analiza_train_kol;
by &zmienne_czas.;
if a;
run;

data analiza_valid;
merge analiza_train(in=a) analiza_valid_kol;
by &zmienne_czas.;
if a;
run;

proc sort data=analiza_valid out=zmienna_czas;
by &zmienne_czas.;
run;

%end;

%mend OcenaZmiennych;

%OcenaZmiennych();

/* Porzadkowanie kolumn wynikowych */
data zmienne;
set zmienna_czas;
drop &zmienne_czas.;
run;

/* Maksymalny udzial brakow w kazdej zmiennej */
proc means data=zmienne noprint;
var _all_;
output out=analiza_max max=max_var1_train max_var2_train max_var3_train
                           max_var1_valid max_var2_valid max_var3_valid;
run;

data analiza_max2;
length &zmienne_czas. $12;
set analiza_max (drop=_type_ _freq_);
&zmienne_czas. = 'Max';
run;

/* Raport: maksymalny udzial brakow oraz tabela po czasie */
proc print data=analiza_max2;
title "Maksymalny udzial brakow danych (train vs valid)";
run;

proc print data=zmienna_czas;
title "Braki w zmiennych po czasie (train vs valid)";
run;
