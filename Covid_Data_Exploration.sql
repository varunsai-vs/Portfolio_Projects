-- COVID DATA EXPLORATION USING SQL

-- probability of dying

select location,date,total_cases,total_deaths,round(((total_deaths/total_cases)*100),2) as death_percentage
from Portfolio_Projects.dbo.CovidDeaths
where location = 'India'
order by 1,2

-- percent of population infected

select location,date,total_cases,population,round(((total_cases/population)*100),2) as percentage_of_population
from Portfolio_Projects.dbo.CovidDeaths
where location = 'India'
order by 1,2

-- countries with highest infection rate wrt population

select location,max(population) as population,max(total_cases) as infection_rate, max(round(((total_cases/population)*100),2)) as percentage_of_population
from Portfolio_Projects.dbo.CovidDeaths
group by location
order by 4 desc

-- countries with highest deaths

select
	location,
	max(population) as population,
	max(cast(total_deaths as int)) as no_of_deaths,
	max(round(((cast(total_deaths as int)/population)*100),2)) as percentage_of_population
from
	Portfolio_Projects.dbo.CovidDeaths
where
	continent is not null
group by
	location
order by
	3 desc

-- continents with highest deaths

select
	continent,
	max(cast(total_deaths as int)) as no_of_deaths
from
	Portfolio_Projects.dbo.CovidDeaths
where
	continent is not null
group by
	continent
order by
	no_of_deaths desc

-- daily cases and deaths globally

select
	date, 
	sum(cast(total_cases as int)) as total_cases, 
	sum(cast(total_deaths as int)) as total_deaths, 
	sum(cast(total_deaths as int))/sum(cast(total_cases as int)) * 100 as death_percentage
from
	Portfolio_Projects.dbo.CovidDeaths
where
	continent is not null
group by
	date
order by
	1,2

-- total vaccinations in the world

with popsvac as
(
select
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	sum(convert(int, vac.new_vaccinations)) over(partition by dea.location order by dea.location, dea.date) as total_vaccinations
from
	Portfolio_Projects..CovidDeaths as dea
join
	Portfolio_Projects..CovidVaccinations as vac
on
	dea.location = vac.location
and
	dea.date = vac.date
where
	dea.continent is not null
	)

	select *, (total_vaccinations/population)*100 as vac_pct from popsvac

-- temp table

drop table if exists percent_population_vaccinated
create table percent_population_vaccinated
(
	continent nvarchar(255),
	location nvarchar(255),
	date datetime,
	population numeric,
	new_vaccinations numeric,
	total_vaccinations numeric
)

insert into percent_population_vaccinated

select
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	sum(convert(int, vac.new_vaccinations)) over(partition by dea.location order by dea.location, dea.date) as total_vaccinations
from
	Portfolio_Projects..CovidDeaths as dea
join
	Portfolio_Projects..CovidVaccinations as vac
on
	dea.location = vac.location
and
	dea.date = vac.date

select *, (total_vaccinations/population)*100 as vac_pct from percent_population_vaccinated


USE Portfolio_Projects;
GO
-- create view for tableau

create view percent_population_vaccinated_view as
select
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	sum(convert(int, vac.new_vaccinations)) over(partition by dea.location order by dea.location, dea.date) as total_vaccinations
from
	Portfolio_Projects..CovidDeaths as dea
join
	Portfolio_Projects..CovidVaccinations as vac
on
	dea.location = vac.location
and
	dea.date = vac.date
where
	dea.continent is not null

select * from percent_population_vaccinated_view
