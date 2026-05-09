create database it_incident_project;
use it_incident_project;
create table incident (
Incident_ID varchar(50) Not Null,
Created_Date Date,
Resolved_Date Date,
Priority varchar(20),
Category varchar(50),
Subcategory varchar(50),
Assigned_Group varchar(50),
Status varchar(50),
SLA_Status varchar(20),
Resolution_Time_Hours decimal(5,2),
Reopen_Count int,
Location varchar(50)
);

#Total Incidents
SELECT COUNT(*) AS Total_Incidents
FROM incident;

#SLA Breach
SELECT 
    SLA_Status,
    COUNT(*) AS Total
FROM incident
GROUP BY SLA_Status;

#Top Recurring Issues
SELECT 
    Category,
    COUNT(*) AS Incident_Count
FROM incident
GROUP BY Category
ORDER BY Incident_Count DESC;

#Average Resolution Time
SELECT 
    AVG(Resolution_Time_Hours) AS Avg_Resolution_Time
FROM incident;

#Monthly Ticket Trend
SELECT 
    MONTH(Created_Date) AS Month_No,
    COUNT(*) AS Tickets
FROM incident
GROUP BY MONTH(Created_Date)
ORDER BY Month_No;