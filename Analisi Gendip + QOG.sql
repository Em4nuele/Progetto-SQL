/* 

-DESCRIZIONE DEL PROGETTO

	Ho deciso di integrare il dataset QOG per rendere l’analisi più completa e interessante
	ed anche per testare le mie capacità nell’integrare dataset diversi.
	Il Quality of Government (QoG) dataset è un database che raccoglie
	indicatori politici e istituzionali integrando anche dati provenienti da diverse fonti 
	(come V-Dem, World Bank e Freedom House).
	
	Nel dataset QOG ho eliminato tutti i campi mantenendo esclusivamente
	nome del paese, anno, indice di democrazia liberale, indice di corruzione, codice cow per le join.

	Per Gendip invece ho integrato una materialized view che sostituisce la tabella originale 
	per la codifica dei campi da numerici a testuali.

	L’analisi è stata sviluppata in tre dimensioni: temporale, geografica e politico-istituzionale.
	Per semplificare l'analisi sono state create tre diverse materialized view.

-VIEW TEMPORALE

	• Analisi dell’evoluzione del divario di genere nel tempo
	• Calcolo della variazione annuale del divario
	• Variazione media del divario nel lungo periodo
	• Individuazione del livello iniziale del divario
	• Individuazione del livello finale del divario
	• Identificazione dell’anno con il maggiore miglioramento del gap
	• Calcolo della media del divario per decennio
	• Calcolo della variazione media del divario per decennio
	• Confronto del divario tra periodo precedente e successivo al 2000
	• Misurazione della stabilità del cambiamento tramite deviazione standard
	• Regressione lineare per individuare il trend di lungo periodo
	• Previsione dell’anno teorico di azzeramento del gap tra uomini e donne

-VIEW GEOGRAFICA

	• Calcolo del divario medio di genere per continente
	• Analisi della percentuale media di donne per continente
	• Misurazione della variabilità della rappresentanza femminile tra i paesi dello stesso continente
	• Individuazione dei paesi con parità di genere
	• Calcolo della rappresentanza complessiva di uomini e donne per continente
	• Misurazione della deviazione standard del gap tra i paesi di ogni continente
	• Analisi della distribuzione dei paesi per livello di squilibrio di genere
	• Classificazione dei paesi in quattro livelli di squilibrio (equilibrio, moderato, forte, estremo)
	• Identificazione dei 10 paesi con il maggiore squilibrio di genere a livello globale
	• Identificazione dei 10 paesi con il maggiore squilibrio di genere per continente
	
-VIEW POLITICA

	• Classificazione dei regimi in categorie basate sull’indice di democrazia liberale
	• Identificazione dei paesi con politica estera femminista
	• Ranking dei paesi per livello di democrazia
	• Analisi del divario di genere per continente e tipologia di regime politico
	• Confronto del divario medio tra democrazie e autocrazie
	• Analisi del rapporto tra regime politico e gap di genere nei diversi continenti
	• Gap autocrazie − gap democrazie
	• Analisi percentuale di uomini e donne negli incarichi diplomatici nei paesi democratici
	• Identificazione dei ruoli diplomatici con maggiore presenza femminile per continente
	• Confronto tra paesi con e senza politica estera femminista nella percentuale di donne nella diplomazia
	• Analisi della relazione tra rappresentanza parlamentare femminile e presenza di donne nella diplomazia
	• Confronto tra paesi con e senza politica estera femminista all’interno delle stesse fasce di rappresentanza parlamentare
	• Livelli di corruzione per paesi con maggior rappresentanza femminile in politica estera
	• Relazione tra livello di corruzione/democrazia liberale e presenza femminile 
	
	In questa ultima sezione dell'analisi è stato preso come riferimento l'anno 2021 come ultimo
	periodo rilevato in entrambi i dataset.
	
	L’analisi politica mostra una correlazione tra livello di democrazia e minore
	divario di genere nella diplomazia.
	
	Le democrazie liberali presentano valori medi più equilibrati rispetto alle autocrazie.
	
	Le fasce di rappresentanza parlamentare femminile mostrano che la politica estera femminista
	può essere associata a una maggiore presenza di donne negli incarichi diplomatici
	in alcuni contesti.
	
	La diplomazia appare progressivamente più equilibrata tra uomini e donne nel lungo periodo, 
	ma esistono differenze nel contesto geografico e istituzionale.
	
--------------------------------------------------------------------------------------------------------

- Non sono state incluse le classificazioni delle democrazie/autocrazie nella view politica
	per non introdurre vincoli nelle soglie, mantenendo all'interno solo dati indispensabili. 
	
-COM'E' STATA INTEGRATA L'IA
	
	Per quanto riguarda la regressione lineare, la previsione dell’anno di azzeramento del gap
	e il confronto per fasce di rappresentanza parlamentare, ho utilizzato l’IA come supporto
	per individuare le relative funzioni che non conoscevo.
	Queste analisi sono state comunque implementate direttamente nel progetto, insieme ad 
	alcuni grafici generati con IA per visualizzare più chiaramente il trend.
	
	L’IA è stata inoltre utilizzata per suggerire insight relativi all'analisi politica,
	e per supportare il debug delle query più complesse, nelle quali risulta difficile
	individuare visivamente eventuali errori nei risultati.

*/

-- GENDIP
----------------------------------------------------

create table gendip (
	year_gendip integer,
	cname_send text,
	main_posting int,
	title text,
	gender text,
	cname_receive text,
	
	ccode_send integer,
	ccodealp_send text,
	ccodecow_send integer,
	
	region_send text,
	gme_send numeric,
	v2lgfemleg_send numeric,
	ffp_send numeric,
	
	ccode_receive integer,
	ccodealp_receive text,
	ccodecow_receive integer,
	
	region_receive text,
	gme_receive numeric,
	ffp_receive numeric
);

alter table gendip
add column id serial primary key;

update gendip
set cname_send = trim(cname_send), cname_receive = trim(cname_receive);

delete from gendip
where cname_receive = '9999';

update gendip
set v2lgfemleg_send = null
where v2lgfemleg_send = 9999;

update gendip
set region_send = 3
where cname_send = 'North Macedonia';

update gendip
set region_send = 7
where cname_send = 'Guyana';

update gendip
set region_send = 6
where cname_send = 'Tonga';

create index idx_gendip_anno_ccodecow
on gendip(year_gendip, ccodecow_send);

-- QOG
----------------------------------------------------

create table qog(
	cname text,
	year_qog int,
	ccodecow int,
	vdem_libdem numeric,
	vdem_corr numeric
);

update qog
set ccodecow = null
where ccodecow = 9999;

delete from qog
where ccodecow is null;

update qog
set vdem_libdem = null
where vdem_libdem = 9999;

update qog
set vdem_corr = null
where vdem_corr = 9999;

alter table qog
rename column vdem_libdem to idx_democrazia_liberale;

alter table qog
add primary key (ccodecow, year_qog);

-- GENDIP VIEW
----------------------------------------------------------------------------------------------------------

create materialized view gendip_view as
	select
    year_gendip::integer as anno,
    v2lgfemleg_send::numeric as percentuale_donne_parlamento_inviante,

    ccodecow_send::integer as codice_cow,
    ccodecow_receive::integer as codice_cow_ricevente,

    lower(cname_receive) as paese_ricevente,
    lower(cname_send) as paese,

		-- TIPO DI INCARICO
		case main_posting::int
			when 1 then 'incarico_principale'
			when 0 then 'incarico_secondario'
			else null
		end as tipo_di_incarico,

    -- SESSO
    case gender::integer
        when 0 then 'uomo'
        when 1 then 'donna'
        else null
    end as sesso,

    -- TITOLO DIPLOMATICO
    case title::integer
        when 1 then 'charge_affaires'
        when 96 then 'charge_affaires'
        when 2 then 'minister'
        when 3 then 'ambassador'
        when 97 then 'ambassador'
        else 'other'
    end as titolo,

    -- CONTINENTE PAESE INVIANTE
    case region_send::integer
        when 0 then 'africa'
        when 1 then 'asia'
        when 2 then 'america centrale e nord'
        when 3 then 'europa'
        when 4 then 'medio oriente'
        when 5 then 'paesi nordici'
        when 6 then 'oceania'
        when 7 then 'america del sud'
        else null
    end as continente,

    -- GME INVIA
    case gme_send::integer
        when 1 then 'greater middle east'
        when 0 then 'non greater middle east'
        else null
    end as gme_invia,

    -- POLITICA ESTERA FEMMINISTA INVIANTE
    case ffp_send::integer
        when 1 then 'con politica estera femminista'
        when 0 then 'senza politica estera femminista'
        else null
    end as politica_estera_femminista,

    -- CONTINENTE RICEVENTE
    case region_receive::integer
        when 0 then 'africa'
        when 1 then 'asia'
        when 2 then 'america centrale e nord'
        when 3 then 'europa'
        when 4 then 'medio oriente'
        when 5 then 'paesi nordici'
        when 6 then 'oceania'
        when 7 then 'america del sud'
        else null
    end as continente_ricevente,

    -- GME RICEVENTE
    case gme_receive::integer
        when 1 then 'greater middle east'
        when 0 then 'non greater middle east'
        else null
    end as gme_ricevente,

    -- POLITICA ESTERA FEMMINISTA RICEVENTE
    case ffp_receive::integer
        when 1 then 'con politica estera femminista'
        when 0 then 'senza politica estera femminista'
        else null
    end as politica_estera_femminista_ricevente

	from gendip;

----------------------------------------------------------------------------------------------------------
                                        -- ⏳ ANALISI TEMPORALE
                                        -- ░░░░░░░░░░░░░░░░░░░░
----------------------------------------------------------------------------------------------------------

-- -----------------------------------------------------
-- V I E W    T E M P O R A L E
-- -----------------------------------------------------

create materialized view view_temporale as
  with divario as(
	  select
	      anno,
	      round(
	      count(*) filter (where sesso = 'uomo') * 100.0 /
	      nullif(count(*) filter (where sesso in ('uomo','donna')), 0)
	      -
	      count(*) filter (where sesso = 'donna') * 100.0 /
	      nullif(count(*) filter (where sesso in ('uomo','donna')), 0), 2) as divario_genere
	    from gendip_view
			where tipo_di_incarico = 'incarico_principale'
	    group by 
	      anno
)
select
  anno,
  divario_genere,
  divario_genere 
  -
  lag(divario_genere) over (order by anno) as divario_annuale
from divario

-- -----------------------------------------------------
-- analisi divario di genere nel tempo

-- il gap di genere diminuisce nel tempo?
-- -----------------------------------------------------

select * 
from view_temporale
where divario_annuale is not null
order by anno;

-- -----------------------------------------------------
-- variazione media del divario nel tempo

-- di quanto cambia mediamente il divario ogni anno?
-- se risultato negativo = riduzione gap
-- se risultato positivo = aumento gap
-- -----------------------------------------------------

select
  round(avg(divario_annuale), 2) as variazione_media
from view_temporale;

-- -----------------------------------------------------
-- ricerca livello iniziale divario

-- quando si parte a misurare il fenomeno? quanto era grave?
-- -----------------------------------------------------

select
  anno,
  divario_genere
from view_temporale
where divario_annuale is not null
order by anno asc
limit 1;

-- -----------------------------------------------------
-- ricerca livello finale divario

-- qual è la situazione nell'ultimo anno rilevato?
-- -----------------------------------------------------

select
  anno,
  divario_genere
from view_temporale
order by anno desc
limit 1;

-- -----------------------------------------------------
-- anno con maggiore miglioramento

-- qual è l'anno dove il divario si riduce maggiormente rispetto al precedente?
-- -----------------------------------------------------

select
  anno,
  divario_annuale as maggiore_miglioramento
from view_temporale
where divario_annuale is not null
order by divario_annuale asc
limit 1;

-- -----------------------------------------------------
-- media divario e variazione per ogni decennio

-- com'era il divario per ogni decennio?
-- -----------------------------------------------------

select
  (anno / 10) * 10 as decennio,
  round(avg(divario_genere), 1) as media_divario,
  round(avg(divario_annuale), 2) as var_media_decennio
from view_temporale
group by 
  (anno / 10) * 10
order by decennio;

-- -----------------------------------------------------
-- confronto divario prima/dopo il 2000

-- c'è una differenza significativa prima e dopo il 2000?
-- -----------------------------------------------------

select
  case 
    when anno < 2000 then 'prima del 2000'
    else 'dopo il 2000'
  end as millennio,
  round(avg(divario_genere), 2) as divario_medio,
  round(avg(divario_annuale), 2) as var_media,
	round(stddev(divario_annuale), 2) as st_dev
from view_temporale
group by
  millennio
order by
	millennio desc;

-- -----------------------------------------------------
-- misurazione stabilità cambiamento

-- il trend è lineare o sono presenti forti oscillazioni?
-- -----------------------------------------------------

select
  round(stddev(divario_annuale), 2) as dev_standard
from view_temporale
where 
	divario_annuale is not null;

-- -----------------------------------------------------
-- regressione lineare e cambiamento strutturale

-- è identificabile un trend?
-- -----------------------------------------------------

select
	-- cambiamento del divario per anno
  round(regr_slope(divario_genere, anno)::numeric, 3) as slope,
	-- regolarità cambiamento nel tempo
  round(regr_r2(divario_genere, anno)::numeric, 3) as r2
from view_temporale;
/*
Regressione Lineare
--------------------
Slope  | ██████████ -0.821
R      | ██████████████████ 0.883

Divario
100 | *
 90 |   *
 80 |     *
 70 |        *
 60 |           *
 50 |              *
     -------------------------
            Anno →
Slope = -0.821  → riduzione costante
R² = 0.883      → trend regolare
*/

-- -----------------------------------------------------
-- previsione anno di azzeramento gap tra uomini e donne

-- in quale anno è previsto un azzeramneto del gap di genere?
-- -----------------------------------------------------
  
select
  round( 
    - regr_intercept(divario_genere, anno)
    /
    regr_slope(divario_genere, anno)) as previsione_anno_azzeramento
from view_temporale;
/*
Divario (%)
100 | ●
 90 |  ●
 80 |   ●
 70 |    ●
 60 |      ●
 50 |        ─
 40 |          ─
 30 |            ─
 20 |               ─
 10 |                  ─
  0 |                     ✖
     --------------------------
     1968      2000      2097
*/
----------------------------------------------------------------------------------------------------------
                                        -- 🌍 ANALISI GEOGRAFICA
                                        -- ░░░░░░░░░░░░░░░░░░░░░
----------------------------------------------------------------------------------------------------------

-- -----------------------------------------------------
-- V I E W    G E O G R A F I C A
-- -----------------------------------------------------

create materialized view view_geografica as
  select
		anno,
    paese,
    continente,
    codice_cow,
		tipo_di_incarico,
  
    count(*) filter (where sesso in ('uomo','donna')) as osservazioni,
    
    round(
    count(*) filter (where sesso = 'uomo') * 100.0 /
    nullif(count(*) filter (where sesso in ('uomo','donna')), 0)
    -
    count(*) filter (where sesso = 'donna') * 100.0 /
    nullif(count(*) filter (where sesso in ('uomo','donna')), 0), 2) as divario_genere,

    round(count(*) filter (where sesso = 'donna') * 100.0 / 
    nullif(count(*) filter (where sesso in ('uomo','donna')), 0), 2) as percentuale_donne,
    
    round(count(*) filter (where sesso = 'uomo') * 100.0 / 
    nullif(count(*) filter (where sesso in ('uomo','donna')), 0), 2) as percentuale_uomini
  from gendip_view
	where tipo_di_incarico = 'incarico_principale'
  group by
		anno,
    paese,
    codice_cow,
		continente,
		tipo_di_incarico;

/*
-- -----------------------------------------------------
-- visualizzazione della quantità media degli incarichi 
-- per continente per escludere dal filtraggio i paesi 
-- con poche occorrenze in query successive
-- -----------------------------------------------------
select
	continente,
	avg(osservazioni) as media_incarichi
from view_geografica
group by
	continente
*/

-- -----------------------------------------------------
-- calcolo divario medio per continente nel 2021

-- quali continenti hanno livelli medi di squilibrio più elevati?
-- -----------------------------------------------------

select
  continente,
  round(avg(divario_genere), 2) as divario_medio
from view_geografica
where osservazioni >= 50
and anno = 2021
group by
  continente
order by
  divario_medio asc;

-- -----------------------------------------------------
-- femminilizzazione per continente nel 2021

-- qual è la percentuale di donne per ogni continente?
-- -----------------------------------------------------

select
  continente,
  round(avg(percentuale_donne),2) as media_x_cont,
  round(stddev_pop(percentuale_donne),2) as st_dev
from view_geografica
where osservazioni >= 50
and anno = 2021
group by
  continente
order by
  media_x_cont desc;

-- -----------------------------------------------------
-- rappresentanza uomini e donne per continente

-- qual è la composizione effettiva di uomini 
-- e donne nel mondo nell'ultimo anno rilevato?
-- -----------------------------------------------------

with statistiche_continenti as(
  select
		anno,
    continente,
    count(*) filter (where sesso = 'uomo') as totale_uomini,
    count(*) filter (where sesso = 'donna') as totale_donne,
    
    round(count(*) filter (where sesso = 'donna') * 100.0 /
    count(*) filter (where sesso in ('uomo','donna')), 2) as percentuale_donne,
    
    round(count(*) filter (where sesso = 'uomo') * 100.0 /
    count(*) filter (where sesso in ('uomo','donna')), 2) as percentuale_uomini,
    
    count(*) filter (where sesso in ('uomo','donna')) as osservazioni
  from gendip_view
  group by
		anno,
    continente
)
select
	anno,
  continente,
  totale_uomini,
  totale_donne,
  percentuale_uomini,
  percentuale_donne
from statistiche_continenti
where osservazioni >= 50
and anno = 2021
order by
	percentuale_donne desc;

-- -----------------------------------------------------
-- quali paesi si avvicinano alla parità di sesso nel 2021?
-- ------------------------------------------------------- 

with uguaglianza_genere as(
  select
    vg.continente,
    vg.paese,
    vg.divario_genere,
    vg.percentuale_donne,
		vg.percentuale_uomini,
    vg.osservazioni,
    q.year_qog
  from view_geografica vg
  left join qog q
  on vg.codice_cow = q.ccodecow
  and q.year_qog = 2021
	where vg.anno = 2021
)
select
  continente,
  paese,
  divario_genere,
  percentuale_donne,
	percentuale_uomini
from uguaglianza_genere
where osservazioni > 50
order by 
 abs(divario_genere) asc
limit 5;

-- -----------------------------------------------------
-- st. dev e media gap per continente

-- quanta differenza c'è tra i paesi di uno 
-- stesso continente nell'ultimo anno rilevato?
-- -----------------------------------------------------

select
  continente,
  round(stddev(divario_genere), 2) as st_dev,
  round(avg(divario_genere), 2) as media_divario
from view_geografica
where osservazioni >= 50
and anno = 2021
group by 
  continente
order by 
  st_dev;

-- -----------------------------------------------------
-- distribuzione paesi per livello squilibrio per continente

-- come è distribuito il livello di squilibrio 
-- in ogni continente nell'ultimo anno rilevato?
-- -----------------------------------------------------

with distribuzione as(
	select
	  continente,
		paese,
		divario_genere as divario_medio
	from view_geografica
	where osservazioni >= 50
	and anno = 2021
)
select
	count(*) as numero_paesi,
	continente,
	 case
    when abs(divario_medio) < 20 then 'equilibrio'
    when abs(divario_medio) < 50 then 'moderato'
    when abs(divario_medio) < 80 then 'forte'
    else 'estremo'
  end as livelli_equilibrio,
	string_agg(paese, ',  ' order by divario_medio desc) as paesi_presenti
from distribuzione
group by
	continente,
	livelli_equilibrio
order by
	continente,
	livelli_equilibrio;

-- -----------------------------------------------------
-- top 10 globale paesi piu sbilanciati (con meno donne)
-- -----------------------------------------------------

select
	continente,
  paese,
  divario_genere as divario_medio,
  percentuale_donne,
  percentuale_uomini
from view_geografica
where osservazioni >= 50
and anno = 2021
order by 
  divario_medio desc
limit 10;
  
-- -----------------------------------------------------
-- top 10 paesi più sbilanciati per continente (con meno donne)
-- -----------------------------------------------------

with top_10 as (
  select
    paese,
    continente,
    divario_genere,
    dense_rank() over (partition by continente order by divario_genere desc) as classifica
  from view_geografica
  where osservazioni >= 50
	and anno = 2021
)
select 
  paese,
  continente,
  divario_genere,
  classifica
from top_10
where classifica <= 10;

----------------------------------------------------------------------------------------------------------
                                  -- 🏛 ANALISI POLITICO-ISTITUZIONALE
                                  -- ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░
----------------------------------------------------------------------------------------------------------

-- -----------------------------------------------------
-- V I E W    P O L I T I C A 
-- -----------------------------------------------------

create materialized view view_politica as
  select
		q.year_qog,
		q.cname,
		q.idx_democrazia_liberale,
    vg.codice_cow,
    vg.osservazioni,
		vg.continente,
    vg.divario_genere,
    vg.percentuale_donne,
    vg.percentuale_uomini
  from view_geografica vg
  inner join qog q
  on vg.codice_cow = q.ccodecow
	and vg.anno = q.year_qog
	where tipo_di_incarico = 'incarico_principale';
	
-- -----------------------------------------------------
-- classificazione regime e politica estera 
-- femminista per ogni paese
-- -----------------------------------------------------

with regime as(
	select distinct
		anno,
		paese,
		politica_estera_femminista,
		codice_cow
	from gendip_view
	where anno = 2021
),
qog_tab as(
	select
		year_qog,
		cname,
		ccodecow,
		idx_democrazia_liberale
	from qog
	where year_qog = 2021
)
select
	r.paese,
	q.idx_democrazia_liberale, 
	case -- valori coerenti con V-Dem
		when q.idx_democrazia_liberale < 0.1 then 'autocrazia chiusa'
		when q.idx_democrazia_liberale < 0.3 then 'autocrazia elettorale'
		when q.idx_democrazia_liberale < 0.7 then 'democrazia elettorale'
		else 'democrazia liberale'
	end as classificazione,
  
	case when r.politica_estera_femminista = 'con politica estera femminista' 
		then 'con politica estera'
    else 'senza politica estera femminista'
  end as pol_est_fem
	
from qog_tab q
inner join regime r
on q.ccodecow = r.codice_cow
and q.year_qog = r.anno
where q.idx_democrazia_liberale is not null
and q.idx_democrazia_liberale > 0.7
and r.politica_estera_femminista = 'con politica estera femminista'
order by 
	pol_est_fem,
	q.idx_democrazia_liberale desc;

-- -----------------------------------------------------
-- rank paesi per democrazia

-- quali paesi sono classificati come "più democratici" 
-- nel 2021? 
-- (ultimo anno con dati presenti in comune tra gendip e qog)
-- -----------------------------------------------------

with classificazione_democrazie as (
	select
		cname,
		idx_democrazia_liberale,
		case
			when idx_democrazia_liberale < 0.1 then 'autocrazia chiusa'
			when idx_democrazia_liberale < 0.3 then 'autocrazia elettorale'
			when idx_democrazia_liberale < 0.7 then 'democrazia elettorale'
			else 'democrazia liberale'
		end as classificazione,
		idx_democrazia_liberale,
		dense_rank() over (order by idx_democrazia_liberale desc) as rank_idx_dem_lib
	from qog
	where year_qog = 2021
	and idx_democrazia_liberale is not null
)
select * 
from classificazione_democrazie;
--where rank_idx_dem_lib = 1 -- paese più democratico e con idx democrazia liberale più alto

-- -----------------------------------------------------
-- variazione gap genere per continente e 
-- e tipo di democrazia nel 2021

-- misurazione media, mediana, deviazione standard
-- -----------------------------------------------------

with classificazione_paesi as (
  select
		codice_cow,
    cname,
    continente,
		divario_genere,
		idx_democrazia_liberale,
		
		case
			when idx_democrazia_liberale < 0.1 then 'autocrazia chiusa'
			when idx_democrazia_liberale < 0.3 then 'autocrazia elettorale'
			when idx_democrazia_liberale < 0.7 then 'democrazia elettorale'
			else 'democrazia liberale'
		end as classificazione,

    case
			when idx_democrazia_liberale < 0.1 then 1
			when idx_democrazia_liberale < 0.3 then 2
			when idx_democrazia_liberale < 0.7 then 3
			else 4
		end as numerazione
  from view_politica
  where year_qog = 2021
	and idx_democrazia_liberale is not null
)
select
  count(distinct codice_cow) as totale_paesi,
  continente,
  classificazione,
  round(avg(divario_genere),2) as media_divario,
  round(percentile_cont(0.5) within group (order by divario_genere)::numeric, 2 ) as mediana,
  round(stddev_pop(divario_genere), 2) as st_dev, -- stddev_pop per non ottenere null sui singoli paesi
  string_agg(distinct cname, ',  ' order by cname desc) as paesi_presenti
from classificazione_paesi
group by
  continente,
  classificazione,
  numerazione
order by
  continente,
  numerazione;

-- -----------------------------------------------------
-- differenza media tra democrazie ed autocrazie
-- nell'ultimo anno rilevato

-- dove c'è più democrazia c'è meno divario?
-- -----------------------------------------------------

with classifica as (
  select
		codice_cow,
    cname,
		divario_genere,
		idx_democrazia_liberale
	from view_politica
	where idx_democrazia_liberale is not null
	and year_qog = 2021
	and osservazioni >= 50
),
democrazie as(
	select
		divario_genere,
		cname,
		codice_cow,
		case
			when idx_democrazia_liberale < 0.1 then 'autocrazia chiusa'
			when idx_democrazia_liberale < 0.3 then 'autocrazia elettorale'
			when idx_democrazia_liberale < 0.7 then 'democrazia elettorale'
			else 'democrazia liberale'
		end as classificazione
	from classifica
)
select
  count(distinct codice_cow) as totale_paesi,
  classificazione,
  round(avg(divario_genere),2) as media_div_gen,
  round(stddev_pop(divario_genere),2) as st_dev,
  string_agg(distinct cname, ',  ') as paesi_presenti
from democrazie
group by
  classificazione;
  
-- -----------------------------------------------------
-- analisi continente per regime e variazione 
-- gap per ogni combinazione

-- il regime politico ha lo stesso peso in 
-- tutte le aree del mondo?
-- -----------------------------------------------------

with analisi_continente as (
  select
		codice_cow,
    cname,
    continente,
		divario_genere,
		idx_democrazia_liberale,
    case
      when idx_democrazia_liberale <= 0.4 then 'autocrazia'
      else 'democrazia'
    end as classificazione
  from view_politica
  where idx_democrazia_liberale is not null
  and year_qog = 2021
  and osservazioni >= 50
)
select
  count(distinct codice_cow) as totale_paesi,
  continente,
  classificazione,
  round(avg(divario_genere),0) as media_gap,
  round(stddev_pop(divario_genere),2) as st_dev,
  string_agg(distinct cname, ', ') as lista_paesi
from analisi_continente
group by
  continente,
  classificazione
order by
  continente;

-- -----------------------------------------------------
-- Gap autocrazie − gap democrazie

-- valore alto  - gap maggiore nelle autocrazie / forte influenza del regime.
-- valore basso - differenza ridotta tra regimi / influenza del regime debole.
-- null         - confronto non possibile per mancanza di uno dei due regimi nel continente
-- 							- oceania e paesi nordici non hanno autocrazie
-- -----------------------------------------------------

with medie_continente as (
  select
		codice_cow,
    cname,
    continente,
		avg(divario_genere) as media_gap,
		idx_democrazia_liberale,
    case
      when idx_democrazia_liberale <= 0.4 then 'autocrazia'
      else 'democrazia'
    end as classificazione
  from view_politica 
  where idx_democrazia_liberale is not null
  and osservazioni >= 50
  and year_qog = 2021
	group by
		codice_cow,
    cname,
    continente,
		idx_democrazia_liberale
)
select
  continente,
  round(
  avg(case when classificazione = 'autocrazia' then media_gap end)
  -
  avg(case when classificazione = 'democrazia' then media_gap end), 2) as influenza_regime
from medie_continente
group by
  continente
having
    count(case when classificazione = 'autocrazia' then 1 end) > 0
    and
    count(case when classificazione = 'democrazia' then 1 end) > 0
order by 
  influenza_regime desc;

/*  -- verifica paesi con valori null 
select
	cname,
	continente,
	idx_democrazia_liberale,
	case
		when idx_democrazia_liberale <= 0.4 then 'autocrazia'
		else 'democrazia'
	end as classificazione
from view_politica
where year_qog = 2021
and osservazioni >= 50
and continente in ('oceania','paesi nordici')
order by 
	continente, 
	idx_democrazia_liberale;
*/
-- -----------------------------------------------------
-- qual è la percentuale di uomini e donne negli incarichi 
-- diplomatici per ogni paese e tipo di incarico nel 2021?
-- come varia tra democrazie e autocrazie?
-- -----------------------------------------------------

with classificazione_paesi as(
  select
		gv.codice_cow,
    gv.anno,
    gv.paese,
    gv.tipo_di_incarico,
		vp.divario_genere,
		vp.idx_democrazia_liberale,
  
    round(count(*) filter (where gv.sesso = 'donna') * 100.0
    /
    nullif(count(*) filter (where gv.sesso in ('uomo','donna')),0),2) as perc_incarichi_donne,
		
    round(count(*) filter (where gv.sesso = 'uomo') * 100.0
    /
    nullif(count(*) filter (where gv.sesso in ('uomo','donna')), 0),2) as perc_incarichi_uomini,
  
    case 
			when gv.politica_estera_femminista = 'con politica estera femminista' 
			then 'con politica estera femminista'
	    else 'senza politica estera femminista'
		end as pol_est_fem,

		case
			when idx_democrazia_liberale <= 0.4 then 'autocrazia'
			else 'democrazia'
    end as classificazione
		
  from gendip_view gv
  inner join view_politica vp
  on gv.codice_cow = vp.codice_cow
	and gv.anno = vp.year_qog  
	where gv.anno = 2021
  and gv.sesso in ('uomo','donna')
  
	group by
		gv.codice_cow,
    gv.anno,
    gv.paese,
    gv.tipo_di_incarico,
		vp.divario_genere,
		vp.idx_democrazia_liberale,
		gv.politica_estera_femminista
)
select
	paese,
	tipo_di_incarico,
	perc_incarichi_donne,
	perc_incarichi_uomini,
	divario_genere,
	pol_est_fem,
	classificazione
from classificazione_paesi
order by
  pol_est_fem,
  paese,
  tipo_di_incarico;

-- -----------------------------------------------------
-- quali sono i titoli con maggior presenza femminile
-- per ogni continente?
-- -----------------------------------------------------

select
	titolo,
	continente,
	count(*) as totale_incarichi,  
	round(
	count(*) filter (where sesso = 'donna') * 100.0
	/
	nullif(count(*),0),2) as percentuale_donne,
	
	round(
	count(*) filter (where sesso = 'uomo') * 100.0
	/
	nullif(count(*),0),2) as percentuale_uomini
from gendip_view
where anno = 2021
and titolo is not null
and sesso in ('uomo','donna')
group by 
	titolo, 
	continente
having 
	count(*) >= 10 -- solo numero di incarichi significativi
order by
	percentuale_donne desc;

-- -----------------------------------------------------
-- i paesi con politica estera femminista hanno una percentuale 
-- più elevata di donne negli incarichi diplomatici 
-- rispetto ai paesi senza politica estera?
-- -----------------------------------------------------

with politica_estera as(
  select
    gv.anno,
    vp.cname,
    gv.politica_estera_femminista as pol_est_fem,
    round(
    count(*) filter (where gv.sesso = 'donna') * 100.0
    /
    nullif(count(*),0),2) as perc_incarichi_donne
		
  from gendip_view gv
  inner join view_politica vp 
  on gv.codice_cow = vp.codice_cow
  and gv.anno = vp.year_qog
  where gv.anno = 2021
  and gv.sesso in ('uomo','donna')
	and vp.osservazioni >= 50
	group by
		gv.anno,
		vp.cname,
		gv.politica_estera_femminista
)
select
  case 
    when pol_est_fem = 'con politica estera femminista' 
		then 'con politica estera'  
    else 'senza politica estera'
  end as classificazione_paese,
  count(*) as totale_paesi,
  min(perc_incarichi_donne) as perc_min_donne,
  max(perc_incarichi_donne) as perc_max_donne,
  round(avg(perc_incarichi_donne),2) as perc_media_donne,  -- media 
  round(stddev_samp(perc_incarichi_donne),2) as dev_standard,   -- dev_standard
  string_agg(cname, ', ' order by cname) as paesi_presenti  -- paesi presenti
from politica_estera
group by
  pol_est_fem
order by
  perc_media_donne desc;

-- -----------------------------------------------------
-- dentro ogni fascia di rappresentanza parlamentare, 
-- i paesi con politica estera femminista  hanno in media 
-- più donne nella diplomazia rispetto a quelli senza?

-- tra 20-29% = null perchè presenti solo paesi senza 
-- politica estera femminista
-- -----------------------------------------------------

with dati_paesi_2021 as(
  select
    anno,
    paese,
    politica_estera_femminista as politica_estera,
    percentuale_donne_parlamento_inviante as perc_donne_parlamento,
    count(*) filter (where sesso = 'donna') * 100.0
    /
    nullif(count(*),0) as perc_incarichi_donne
  from gendip_view
  where anno = 2021
	and sesso in ('uomo','donna')
  and percentuale_donne_parlamento_inviante is not null
  group by
    anno,
    paese,
    politica_estera_femminista,
    percentuale_donne_parlamento_inviante
),
fasce_parlamento as(
  select
    politica_estera,
    perc_incarichi_donne,
    case
      when perc_donne_parlamento < 20 then '< 20%'
      when perc_donne_parlamento < 30 then '20–29%'
      when perc_donne_parlamento < 40 then '30–39%'
      else '>= 40%'
    end as fasce
  from dati_paesi_2021
)
select
  fasce,
	round(
	  avg(case when politica_estera = 'con politica estera femminista'
	  then perc_incarichi_donne end)
	  -
	  avg(case when politica_estera = 'senza politica estera femminista'
		then perc_incarichi_donne end),2) as perc_donne_pol_est
from fasce_parlamento
group by 
  fasce
order by 
  fasce asc;

-- -----------------------------------------------------
-- I paesi con maggiore rappresentanza femminile 
-- in parlamento hanno minore corruzione 
-- e maggiore democrazia?
-- -----------------------------------------------------

with corruzione as(
	select distinct
		gv.anno,
		gv.codice_cow,
		gv.paese,
		gv.percentuale_donne_parlamento_inviante,
		gv.politica_estera_femminista,
		q.idx_democrazia_liberale,
		q.vdem_corr
	from gendip_view gv
	inner join qog q
	on gv.codice_cow = q.ccodecow
	and gv.anno = q.year_qog
	where gv.anno = 2021
	and gv.sesso in ('uomo','donna')
)
select
	paese,
	vdem_corr,
	idx_democrazia_liberale,
	percentuale_donne_parlamento_inviante,
	politica_estera_femminista
from corruzione
where vdem_corr is not null
and percentuale_donne_parlamento_inviante is not null
order by 
	percentuale_donne_parlamento_inviante desc;

-- -----------------------------------------------------
-- esiste una relazione tra il livello di corruzione e
-- democrazia liberale di un paese e la presenza di
-- donne negli incarichi diplomatici?

-- ± 0,70 = relazione forte
-- ± 0,03 = relazione nessuna relazione

-- la democrazia è più collegata alla presenza femminile
-- nella diplomazia rispetto alla corruzione
-- -----------------------------------------------------

with diplomazia as(
	select
		anno,
		paese,
		codice_cow,
		continente,
		round(
		count(*) filter (where sesso = 'donna') * 100.0
		/
		count(*) filter (where sesso in ('uomo','donna')),2) as perc_donne_dip
	from gendip_view
	where anno = 2021
	and sesso in ('uomo','donna')
	group by
		anno,
		paese,
		codice_cow,
		continente
),
dati as(
	select
		d.continente,
		d.perc_donne_dip,
		q.idx_democrazia_liberale
	from diplomazia d
	inner join qog q
	on d.codice_cow = q.ccodecow
	and d.anno = q.year_qog
	where q.idx_democrazia_liberale is not null
)
select
	continente,
	round(corr(idx_democrazia_liberale, perc_donne_dip)::numeric,2) as correlazione,
	count(*) as numero_paesi
from dati
group by 
	continente
order by 
	correlazione desc;
