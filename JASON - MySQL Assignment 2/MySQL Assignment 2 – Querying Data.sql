-- 1.) 1. Distinct Salary Values:
-- a query to retrieve distinct salaries from the Employees table.
-- Return each salary value once. Ordering ascending makes the output easy to check.
-- Step 1. DISTINCT removes duplicate salary values.
-- Step 2. ORDER BY sorts the resulting list from lowest to highest.

SELECT DISTINCT salary
FROM Employees
ORDER BY salary ASC;

-- 2.) Alias(AS)
-- Show employee age and salary under the requested headings. Employee ID and name are included so each row is
-- identifiable.
-- Step 1. AS assigns the requested headings to age and salary.
-- Step 2. The rows are ordered by employee_id for a stable output.

SELECT employee_id,
	   employee_name,
       age AS Employee_Age,
       salary AS Employee_Salary
FROM Employees
ORDER BY employee_id;

-- 3.) WHERE clause and operators
-- Retrieve employees whose salary is strictly greater than 50,000 and whose hire date is before 1 January 2016. Both
-- conditions must be true.
-- Step 1. AND combines the two filters.
-- Step 2. The strict > and < operators exclude values equal to the stated limits.

SELECT employee_id, employee_name, hire_date, salary
FROM Employees
WHERE salary > 50000
  AND hire_date < '2016-01-01'
ORDER BY employee_id;

-- 4.) Find and fill the missing designation
-- Step 1: find the row with a missing designation
-- Step 2: fill the missing designation
-- Step 3: verify the updated row

-- Step 1. IS NULL is the correct test for a missing value; = NULL does not work in SQL.
-- Step 2. The UPDATE uses employee_id and a NULL check so only the intended row is changed.
-- Step 3. The final SELECT confirms the new designation.

SELECT employee_id, employee_name, designation
FROM Employees
WHERE designation IS NULL;

UPDATE Employees
SET designation = 'Data Scientist'
WHERE employee_id = 5004
  AND designation IS NULL;
  
SELECT employee_id, employee_name, designation
FROM Employees
WHERE employee_id = 5004;

-- 5.) Sorting and Grouping Data:

-- ORDER BY
/* List employees by department ID ascending, then salary descending within each department. Employee ID is a final
   tie-breaker for repeatable ordering */
-- Step 1. The first sort key groups department IDs from low to high.
-- Step 2. The second sort key orders salaries from high to low inside each department.
-- Step 3. The final key makes equal-salary rows deterministic without changing the requested ordering.

SELECT employee_id, employee_name, department_id, salary
FROM Employees
ORDER BY department_id ASC,
         salary DESC,
         employee_id ASC;
         
-- 6. LIMIT - first five hires in 2018
-- Filter to 2018 hires, sort earliest to latest, then return the first five rows.
-- Step 1. The half-open date range includes every date in 2018.
-- Step 2. ORDER BY defines what “first” means.
-- Step 3. LIMIT 5 returns no more than five rows.

SELECT employee_id, employee_name, hire_date, salary
FROM Employees
WHERE hire_date >= '2018-01-01'
  AND hire_date < '2019-01-01'
ORDER BY hire_date ASC, employee_id ASC
LIMIT 5;

-- 7. Aggregate function - Finance salary total
-- Join Employees to Departments to select the Finance department, then add its employee salaries.
-- Step 1. The join connects each employee to a department name.
-- Step 2. SUM adds the salaries of employees in Finance.
-- Step 3. GROUP BY returns one total for Finance.

SELECT d.department_name,
	   SUM(e.salary) AS total_salary
FROM Departments AS d
JOIN Employees AS e
  ON e.department_id = d.department_id
WHERE d.department_name = 'Finance'
GROUP BY d.department_name;

-- 8. Aggregate function - minimum age
-- Find the lowest age recorded in Employees.
-- Step 1. MIN returns the smallest non-NULL value in age.

SELECT MIN(age) as minimum_age
FROM Employees;

-- 9. GROUP BY - maximum salary by location
-- Step 1. MAX returns the highest non-NULL salary in each location.
-- Step 2. LEFT JOIN preserves an empty location; its maximum would be NULL.
-- Step 3. GROUP BY produces one row per location.

SELECT l.location,
       MAX(e.salary) AS maximum_salary
FROM Location AS l
LEFT JOIN Employees AS e
  ON e.location_id = l.location_id
GROUP BY l.location
ORDER BY l.location;

-- 10. GROUP BY - average salary for Analyst designations
-- Calculate a separate average for every designation containing the word Analyst.
-- Step 1. LIKE with %Analyst% matches designations containing Analyst.
-- Step 2. GROUP BY designation gives one average per matching designation.
-- Step 3. ROUND formats the average to two decimal places.

SELECT designation,
       ROUND(AVG(salary) , 2) AS average_salary
FROM Employees
WHERE designation LIKE '%Analyst%'
GROUP BY designation
ORDER BY designation;

-- 11. HAVING - departments with fewer than three employees
-- Count employees by department and return groups whose count is below three.
-- Step 1. LEFT JOIN keeps departments with no employees, if any.
-- Step 2. COUNT(e.employee_id) counts only matched employees.
-- Step 3. HAVING filters grouped results after the counts are calculated.

SELECT d.department_id,
       d.department_name,
       COUNT(e.employee_id) AS employee_count
FROM Departments AS d
LEFT JOIN Employees AS e
  ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) < 3
ORDER BY d.department_id;

-- 12. HAVING - locations with female average age below 30
-- Filter to female employees, group them by location, then retain locations whose average female age is below 30.
-- Step 1. WHERE restricts the rows to female employees before grouping.
-- Step 2. AVG calculates an average for each location.
-- Step 3. HAVING applies the below-30 rule to each grouped average.

SELECT l.location,
       ROUND(AVG(e.age) , 2) AS average_female_age
FROM location AS l
JOIN Employees AS e
  ON e.location_id = l.location_id
WHERE e.gender = 'F'
GROUP BY l.location_id , l.location
HAVING AVG(e.age) < 30
ORDER BY l.location;

-- 13. INNER JOIN - employees and department names
/* List each assigned employee, designation, and department name. An INNER JOIN returns rows that have a matching
department */

-- Step 1. The join condition matches each employee department_id to the department primary key.
-- Step 2. All 30 seed employees have a valid department, so all 30 appear.

SELECT e.employee_name,
       e.designation,
       d.department_name
FROM Employees AS e
INNER JOIN Departments AS d
  ON e.department_id = d.department_id
ORDER BY e.employee_id;

-- 14. LEFT JOIN - employee count in every department
-- List every department with its employee count, including a department with zero employees if one exists.
-- Step 1. LEFT JOIN preserves every row from Departments.
-- Step 2. COUNT(e.employee_id) returns 0 for an unmatched department.
-- Step 3. The supplied data has at least one employee in every department.

SELECT d.department_id,
       d.department_name,
       COUNT(e.employee_id) AS employee_count
FROM Departments AS d
LEFT JOIN Employees AS e
  ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_id;

-- 15. RIGHT JOIN - every location and assigned employee
/* Display every location, together with each employee assigned there. The RIGHT JOIN keeps locations even if no
employee matches */

-- Step 1. RIGHT JOIN preserves all rows from Location.
-- Step 2. An unassigned location would have NULL in the employee columns.
/* Step 3. All four supplied locations currently have employees, so the expected result contains 30 matched rows and no NULL
employee names */

SELECT l.location,
       e.employee_id,
       e.employee_name
FROM Employees AS e
RIGHT JOIN Location AS l
  ON e.location_id = l.location_id
ORDER BY l.location_id, e.employee_id;




   

