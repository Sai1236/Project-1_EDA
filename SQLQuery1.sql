Select *
from Project_2..CovidDeaths$;

--Select *
--from Project_2.dbo.CovidVaccinations$
--order by 3;

Select location,date,total_cases,new_cases,total_deaths,population
from Project_2..CovidDeaths$
order by 1,2;

--looking at total cases vs total deaths
Select location,date,total_cases,total_deaths,(total_deaths/total_cases)*100 as Death_rate
from Project_2..CovidDeaths$;

Select location,date,total_cases,total_deaths,(total_deaths/total_cases)*100 as Death_rate
from Project_2..CovidDeaths$
where location = 'India';

Alter Table Project_2..CovidDeaths$
add Death_rate DECIMAL(10,3);

update Project_2..CovidDeaths$
set Death_rate  = (total_deaths/total_cases)*100

Alter Table Project_2..CovidDeaths$
Drop Column Death_rate;

--looking at total cases vs population
Select location,date,total_cases,population,(total_cases/population)*100 as Cases_Percent
from Project_2..CovidDeaths$;

Select location,date,total_cases,population,(total_cases/population)*100 as Cases_Percent
from Project_2..CovidDeaths$
where location = 'India';

Alter Table Project_2..CovidDeaths$
add Cases_Percent Decimal(10,3);

update Project_2..CovidDeaths$
set Cases_Percent  = (total_cases/population)*100

--Looking at countries with highest infection rate compared to population.
Select Location,population,MAX(Total_Cases) As Highest_InfectionCount,Max(Cases_Percent) As Maximum_Percent_Affected
from Project_2..CovidDeaths$
group by Location,population
order by Maximum_Percent_Affected desc;

-- showing countries with highest death count per population as in a continent
Select *
from Project_2..CovidDeaths$;

Select Location,MAX(cast(total_deaths as int)) As Death_Count
from Project_2..CovidDeaths$
where continent is not null
group by location
order by Death_Count desc;


-- death count by continent
Select continent,MAX(cast(total_deaths as int)) As Death_Count
from Project_2..CovidDeaths$
where continent is not null
group by continent
order by Death_Count desc;

-- death count by location
Select location,MAX(cast(total_deaths as int)) As Death_Count
from Project_2..CovidDeaths$
where continent is null
group by location
order by Death_Count desc;

--Global Numbers

Select date,sum(new_cases) as Total_cases,sum(cast(new_deaths as int)) as Total_deaths,sum(cast(new_deaths as int))/sum(new_cases)*100 as percentage
from Project_2..CovidDeaths$
where continent is not null
group by date
order by date;

Select sum(new_cases) as Total_cases,sum(cast(new_deaths as int)) as Total_deaths,sum(cast(new_deaths as int))/sum(new_cases)*100 as percentage
from Project_2..CovidDeaths$
where continent is not null


-- looking at total population vs total vaccination
Select d.continent,d.location,d.date,d.population,v.new_vaccinations,
sum(cast(v.new_vaccinations as int)) over(partition by d.location order by d.location,d.date) as people_Vaccinated
from Project_2..CovidDeaths$ d
join Project_2..CovidVaccinations$ v
on d.location = v.location
and d.date = v.date
where d.continent is not null
order by 2,3;


--with cte
With PopvsVac(Continent, Location, Date, Population,new_vaccinations, people_Vaccinated)
as
(
Select d.continent,d.location,d.date,d.population,v.new_vaccinations,
sum(cast(v.new_vaccinations as int)) over(partition by d.location order by d.location,d.date) as people_Vaccinated
from Project_2..CovidDeaths$ d
join Project_2..CovidVaccinations$ v
on d.location = v.location
and d.date = v.date
where d.continent is not null
--order by 2,3
)
Select * , (people_Vaccinated/Population)*100 as Percent_Vaccinated
From PopvsVac


--Temp Table
Drop Table if exists #Percent_Vaccinated
Create Table #Percent_Vaccinated
(
Continent nvarchar(255),
LOCATION NVARCHAR(255),
Date datetime,
Population numeric,
new_vaccinations numeric,
people_Vaccinated numeric
)

Insert into #Percent_Vaccinated
Select d.continent,d.location,d.date,d.population,v.new_vaccinations,
sum(cast(v.new_vaccinations as int)) over(partition by d.location order by d.location,d.date) as people_Vaccinated
from Project_2..CovidDeaths$ d
join Project_2..CovidVaccinations$ v
on d.location = v.location
and d.date = v.date
--where d.continent is not null

Select * , (people_Vaccinated/Population)*100 as Percent_Vaccinated
From #Percent_Vaccinated

