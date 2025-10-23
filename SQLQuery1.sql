select *
from PortfolioProject..CovidDeaths$
where continent is not null
order by 3,4

--select *
--from PortfolioProject..CovidVacinations$
--order by 3,4

-- select data i will be using

select location,date,total_cases,new_cases,total_deaths,population
from PortfolioProject..CovidDeaths$
order by 1,2

--looking at total cases and total deaths
-- shows death percantage per cases in turkey
select location,date,total_cases,total_deaths,(total_deaths/total_cases)*100 as DeathPercantage
from PortfolioProject..CovidDeaths$
where location like 'turkey'
order by 1,2

--looking at total cases and population
-- shows what percantage of population got covid in turkey
select location,date,total_cases,population,(total_cases/population)*100 as InfectedPercantage
from PortfolioProject..CovidDeaths$
where location like 'turkey'
order by 1,2

--looking at countries with highest infection rate compared to population

select location,population, MAX(total_cases) as HighInfectionCount,MAX((total_cases/population))*100 as InfectedPercantage
from PortfolioProject..CovidDeaths$
--where location like 'turkey'
group by population, location
order by InfectedPercantage desc

-- showing countries with highest death count per population

select location,MAX(cast (total_deaths as int)) as TotalDeathCount
from PortfolioProject..CovidDeaths$
where continent is not null
group by location
order by TotalDeathCount desc

--showing countries with highest death count per population for continents

select location,MAX(cast (total_deaths as int)) as TotalDeathCount
from PortfolioProject..CovidDeaths$
where continent is  null
group by location
order by TotalDeathCount desc

--GLOBAL NUMBERS

select date,SUM(new_cases),SUM(cast(new_deaths as int)),(SUM(cast(new_deaths as int))/SUM(new_cases))*100 as DeathPercantage
from PortfolioProject..CovidDeaths$
where continent is not null
group by date
order by 1,2

-- total deaths and cases globally
select SUM(new_cases) as TotalCases,SUM(cast(new_deaths as int)) as TotalDeaths,(SUM(cast(new_deaths as int))/SUM(new_cases))*100 as DeathPercantage
from PortfolioProject..CovidDeaths$
where continent is not null
order by 1,2

--looking at total population vs vacinations

select dea.continent,dea.location,dea.date, dea.population, vac.new_vaccinations,
SUM(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location , dea.date) as RollingPeopleVacinated
from PortfolioProject..CovidDeaths$ dea
join PortfolioProject..CovidVacinations$ vac
 on dea.location = vac. location
 and dea.date = vac. date
 where dea.continent is not null


 --USE CTE
 with PopvsVac (continent,location,date,population, new_vaccinations,RollingPeopleVacinated)
 as
(
select dea.continent,dea.location,dea.date, dea.population, vac.new_vaccinations,
SUM(cast(vac.new_vaccinations as int)) over (partition by dea.location order by dea.location , dea.date) as RollingPeopleVacinated
from PortfolioProject..CovidDeaths$ dea
join PortfolioProject..CovidVacinations$ vac
 on dea.location = vac. location
 and dea.date = vac. date
 where dea.continent is not null and vac.new_vaccinations is not null
 )
 select *, (RollingPeopleVacinated/population)*100 as vacinatedpeoplepercantage from PopvsVac

-- -- TEMP TABLE
--drop table if exists #PercentPopulationVaccinated
-- create table #PercentPopulationVaccinated
-- (
-- continent nvarchar(255),
-- location nvarchar(255),
-- date datetime,
-- population numeric,
-- New_vaccinations numeric,
-- RollingPeopleVacinated numeric
-- )

--Insert into #PercentPopulationVaccinated
-- select dea.continent , dea.location , dea.date , dea.population, vac.new_vaccinations,
--SUM(convert(int,vac.new_vaccinations)) over (partition by dea.location order by  dea.date) as RollingPeopleVacinated
--from PortfolioProject..CovidDeaths$ dea
--join PortfolioProject..CovidVacinations$ vac
-- on dea.location = vac.location
-- and dea.date = vac.date
-- --where dea.continent is not null

-- select *, (RollingPeopleVacinated/population)*100  from #PercentPopulationVaccinated


DROP Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
continent NVARCHAR(255),
location NVARCHAR(255),
population NUMERIC,
date DATETIME,
new_vaccinations NUMERIC,
RollingPeopleVacinated NUMERIC
)

Insert into #PercentPopulationVaccinated
(
    continent,
    location,
    population,
    date,
    new_vaccinations,
    RollingPeopleVacinated
)

select dea.continent, dea.location, dea.population, dea.date, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by  dea.Date) as RollingPeopleVacinated
--, (RollingPeopleVaccinated/population)*100
From PortfolioProject..CovidDeaths$ dea
Join PortfolioProject..CovidVacinations$ vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null and vac.new_vaccinations is not null
--order by 2,3

Select *, (RollingPeopleVacinated/Population)*100
From #PercentPopulationVaccinated

--Creating view

create view  PercentPopulationVaccinated as
select dea.continent, dea.location, dea.population, dea.date, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by  dea.Date) as RollingPeopleVacinated
--, (RollingPeopleVaccinated/population)*100
From PortfolioProject..CovidDeaths$ dea
Join PortfolioProject..CovidVacinations$ vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null and vac.new_vaccinations is not null
--order by 2,3

select * from PercentPopulationVaccinated