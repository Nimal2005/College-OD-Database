-- 1. Department-wise Approved OD Summary (JOIN + GROUP BY + HAVING)
SELECT 
    d.dept_name,
    COUNT(o.request_id) AS total_approved_ods,
    COALESCE(SUM(o.end_date - o.start_date + 1), 0) AS total_od_days
FROM departments d
LEFT JOIN students s ON d.dept_id = s.dept_id
LEFT JOIN od_requests o ON s.student_id = o.student_id AND o.status = 'Approved'
GROUP BY d.dept_name
HAVING COUNT(o.request_id) >= 1
ORDER BY total_od_days DESC;

-- 2. Rank Students by Total Approved OD Days per Department (CTE + Window Function)
WITH student_od_totals AS (
    SELECT 
        s.student_id,
        s.register_no,
        s.full_name,
        d.dept_name,
        COALESCE(SUM(o.end_date - o.start_date + 1), 0) AS approved_days
    FROM students s
    JOIN departments d ON s.dept_id = d.dept_id
    LEFT JOIN od_requests o ON s.student_id = o.student_id AND o.status = 'Approved'
    GROUP BY s.student_id, s.register_no, s.full_name, d.dept_name
)
SELECT 
    dept_name,
    register_no,
    full_name,
    approved_days,
    DENSE_RANK() OVER (PARTITION BY dept_name ORDER BY approved_days DESC) AS dept_rank
FROM student_od_totals;

-- 3. Detect Overlapping Approved OD Requests for the Same Student (Self-Join)
SELECT 
    a.student_id,
    a.request_id AS first_request,
    b.request_id AS conflicting_request,
    a.event_name AS event_one,
    b.event_name AS event_two
FROM od_requests a
JOIN od_requests b 
    ON a.student_id = b.student_id 
    AND a.request_id < b.request_id
WHERE a.status = 'Approved' 
  AND b.status = 'Approved'
  AND a.start_date <= b.end_date 
  AND a.end_date >= b.start_date;

-- 4. Pending Request Turnaround Audit View (CASE + Subquery)
CREATE VIEW pending_od_audit AS
SELECT 
    o.request_id,
    s.register_no,
    s.full_name,
    d.dept_name,
    o.event_name,
    o.event_type,
    CASE 
        WHEN o.event_type IN ('Hackathon', 'Internship') THEN 'High Priority'
        ELSE 'Standard'
    END AS review_priority
FROM od_requests o
JOIN students s ON o.student_id = s.student_id
JOIN departments d ON s.dept_id = d.dept_id
WHERE o.status = 'Pending';
