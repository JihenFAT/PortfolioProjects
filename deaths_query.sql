SELECT 
      location, date, total_cases, new_cases, total_deaths, population
FROM 
      `covidproject-486314.covid_deaths.deaths`
ORDER BY
      1, 2 ;
-- Looking at Total Cases vs Total Deaths 
-- shows likelihood of dying if you contract covid in your country
SELECT 
      location, date, total_cases,total_deaths,(total_deaths/total_cases)*100 as DeathPercentage
FROM 
      `covidproject-486314.covid_deaths.deaths`
WHERE
      location like '%France%'
ORDER BY
      1, 2 ;

-- looking at Total Cases vs Population
-- shows what percentage of population got covid
SELECT 
      location, date, population, total_cases, (total_cases/population)*100 as ContaminationPercentage
FROM 
      `covidproject-486314.covid_deaths.deaths`
WHERE
      location like '%France%'
ORDER BY
      1, 2 ;

-- looking at Countries with Highest Infection Rate compared to Population

SELECT 
      location, population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population))*100 as PercentPopulationInfected
FROM 
      `covidproject-486314.covid_deaths.deaths`

GROUP BY location, population
ORDER BY PercentPopulationInfected DESC ;

-- Showing Countries with Highest Death count per Population

SELECT 
      location, MAX(cast(total_deaths as int)) as TotalDeathCount --convert total_deaths into integer
FROM 
      `covidproject-486314.covid_deaths.deaths`

WHERE continent is not null -- to get only the locations without the continents
GROUP BY location
ORDER BY TotalDeathCount DESC ;

-- GROUP RESULTS BY CONTINENT
SELECT 
      location, MAX(total_deaths) as TotalDeathCount
FROM 
      `covidproject-486314.covid_deaths.deaths`

WHERE continent is null
GROUP BY location
ORDER BY TotalDeathCount DESC ;

-- we can do it another way GROUP BY CONTINENT
-- Showing the continents with the highest death count per population
SELECT 
      continent, MAX(total_deaths) as TotalDeathCount
FROM 
      `covidproject-486314.covid_deaths.deaths`

WHERE continent is not null
GROUP BY continent
ORDER BY TotalDeathCount DESC ;

-- GLOBAL NUMBERS
SELECT 
       date, SUM(new_cases) as TotalNewCases, SUM(new_deaths) as TotalNewDeaths, SUM(new_deaths)/SUM(new_cases)*100 as DeathPercentage
FROM 
      `covidproject-486314.covid_deaths.deaths`

WHERE continent is not null
GROUP BY date

ORDER BY 1, 2 ;

-- Total numbers (SUM) globally 
SELECT 
       SUM(new_cases) as TotalNewCases, SUM(new_deaths) as TotalNewDeaths, SUM(new_deaths)/SUM(new_cases)*100 as DeathPercentage
FROM 
      `covidproject-486314.covid_deaths.deaths`

WHERE continent is not null
ORDER BY 1, 2 ;

-- Join the 2 tables to Look for Total Population vs Vaccinations
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
      , SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated -- Each day we add the total people getting vaccine
FROM `covidproject-486314.covid_deaths.deaths` AS dea
JOIN `covidproject-486314.covid_deaths.vaccinations` AS vac
ON dea.location = vac.location
AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY 2, 3;

-- Use CTE to have the right of using a new generated column
-- Getting the percentage of people getting vaccinated 
WITH PopulationVsVaccinations
AS 
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
      , SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
      
FROM `covidproject-486314.covid_deaths.deaths` AS dea
JOIN `covidproject-486314.covid_deaths.vaccinations` AS vac
ON dea.location = vac.location
AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
)

SELECT *, (RollingPeopleVaccinated/population)*100
FROM PopulationVsVaccinations;

--TEMP TABLE
/*
CREATE TABLE PercentPopulatioVaccinated (
      Continent nvarchar(255),
      Location nvarchar(255),
      Date datetime,
      Population numeric,
      New_vaccinations numeric,
      RollingPeopleVaccinates numeric
);

INSERT INTO PercentPopulatioVaccinated

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
      , SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
      
FROM `covidproject-486314.covid_deaths.deaths` AS dea
JOIN `covidproject-486314.covid_deaths.vaccinations` AS vac
ON dea.location = vac.location
AND dea.date = vac.date
WHERE dea.continent IS NOT NULL

*/

-- CREATING VIEW TO Store Data for later Vizs
/*
CREATE VIEW PercentPopulationVaccinated AS

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
      , SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
      
FROM `covidproject-486314.covid_deaths.deaths` AS dea
JOIN `covidproject-486314.covid_deaths.vaccinations` AS vac
ON dea.location = vac.location
AND dea.date = vac.date
WHERE dea.continent IS NOT NULL

*/