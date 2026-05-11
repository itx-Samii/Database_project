-- ============================================================
--  FEE MANAGEMENT SYSTEM — QUERIES ONLY (Run-Ready)
--  USE fee_management_db;
-- ============================================================

-- ═══════════════════ SECTION A: JOINS ═══════════════════════

-- Q1. Student ka poora profile (3-table INNER JOIN)
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name)  AS student_name,
    s.email,
    s.batch_year,
    d.dept_name,
    p.program_name,
    s.status
FROM STUDENT s
INNER JOIN DEPARTMENT d  ON s.department_id = d.department_id
INNER JOIN PROGRAM    p  ON s.program_id    = p.program_id
ORDER BY s.student_id;


-- Q2. Saare students + unki invoices (LEFT JOIN)
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name)  AS student_name,
    fi.invoice_id,
    fi.semester_no,
    fi.amount_due,
    fi.amount_paid,
    fi.balance,
    fi.status                                AS invoice_status
FROM STUDENT s
LEFT JOIN FEE_INVOICE fi ON fi.student_id = s.student_id
ORDER BY s.student_id, fi.semester_no;


-- Q3. Payment ka poora detail (4-table INNER JOIN)
SELECT
    pay.payment_id,
    pay.payment_date,
    CONCAT(s.first_name, ' ', s.last_name)  AS student_name,
    d.dept_name,
    fi.semester_no,
    fs.fee_type,
    pay.amount,
    pay.payment_method,
    pay.transaction_ref
FROM PAYMENT pay
INNER JOIN STUDENT       s   ON pay.student_id      = s.student_id
INNER JOIN DEPARTMENT    d   ON s.department_id      = d.department_id
INNER JOIN FEE_INVOICE   fi  ON pay.invoice_id       = fi.invoice_id
INNER JOIN FEE_STRUCTURE fs  ON fi.fee_structure_id  = fs.fee_structure_id
ORDER BY pay.payment_date DESC;


-- Q4. Saare students + scholarships (LEFT JOIN)
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name)  AS student_name,
    p.program_name,
    sc.scholarship_name,
    sc.discount_type,
    sc.discount_amount,
    ss.academic_year
FROM STUDENT s
INNER JOIN PROGRAM             p   ON s.program_id      = p.program_id
LEFT  JOIN STUDENT_SCHOLARSHIP ss  ON ss.student_id     = s.student_id
LEFT  JOIN SCHOLARSHIP         sc  ON ss.scholarship_id = sc.scholarship_id
ORDER BY s.student_id;


-- ═══════════════════ SECTION B: WHERE ════════════════════════

-- Q5. Sirf Active students
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name)  AS student_name,
    d.dept_name,
    p.program_name,
    s.batch_year
FROM STUDENT s
INNER JOIN DEPARTMENT d  ON s.department_id = d.department_id
INNER JOIN PROGRAM    p  ON s.program_id    = p.program_id
WHERE s.status = 'Active'
ORDER BY s.student_id;


-- Q6. Pending fines jo Oct 2024 ke baad hain (WHERE + AND)
SELECT
    CONCAT(s.first_name, ' ', s.last_name)  AS student_name,
    f.fine_type,
    f.fine_amount,
    f.issued_date,
    f.status
FROM FINE f
INNER JOIN STUDENT s ON f.student_id = s.student_id
WHERE f.status      = 'Pending'
  AND f.issued_date >= '2024-10-01'
ORDER BY f.issued_date;


-- Q7. Invoices jahan amount 50k-70k ho (WHERE + BETWEEN)
SELECT
    fi.invoice_id,
    CONCAT(s.first_name, ' ', s.last_name)  AS student_name,
    fi.semester_no,
    fi.amount_due,
    fi.amount_paid,
    fi.balance,
    fi.status
FROM FEE_INVOICE fi
INNER JOIN STUDENT s ON fi.student_id = s.student_id
WHERE fi.amount_due BETWEEN 50000 AND 70000
ORDER BY fi.amount_due DESC;


-- Q8. Overdue invoices ka poora detail (WHERE + JOIN)
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name)  AS student_name,
    s.email,
    d.dept_name,
    p.program_name,
    fi.invoice_id,
    fi.semester_no,
    fi.amount_due,
    fi.balance,
    fi.due_date
FROM FEE_INVOICE fi
INNER JOIN STUDENT    s  ON fi.student_id   = s.student_id
INNER JOIN DEPARTMENT d  ON s.department_id = d.department_id
INNER JOIN PROGRAM    p  ON s.program_id    = p.program_id
WHERE fi.status = 'Overdue'
ORDER BY fi.due_date;


-- Q9. Batch 2022 ke online/bank payments (WHERE + IN)
SELECT
    pay.payment_id,
    CONCAT(s.first_name, ' ', s.last_name)  AS student_name,
    s.batch_year,
    pay.amount,
    pay.payment_method,
    pay.payment_date
FROM PAYMENT pay
INNER JOIN STUDENT s ON pay.student_id = s.student_id
WHERE s.batch_year       = '2022'
  AND pay.payment_method IN ('Online', 'Bank Transfer')
ORDER BY pay.payment_date DESC;


-- ══════════════════ SECTION C: GROUP BY ══════════════════════

-- Q10. Department-wise fee collection summary
SELECT
    d.dept_name,
    COUNT(DISTINCT s.student_id)  AS total_students,
    SUM(fi.amount_due)            AS total_billed,
    SUM(fi.amount_paid)           AS total_collected,
    SUM(fi.balance)               AS total_pending
FROM DEPARTMENT d
INNER JOIN STUDENT     s   ON s.department_id = d.department_id
INNER JOIN FEE_INVOICE fi  ON fi.student_id   = s.student_id
GROUP BY d.department_id, d.dept_name
ORDER BY total_billed DESC;


-- Q11. Invoice status distribution
SELECT
    fi.status,
    COUNT(fi.invoice_id)  AS invoice_count,
    SUM(fi.amount_due)    AS total_due,
    SUM(fi.amount_paid)   AS total_paid,
    SUM(fi.balance)       AS total_balance
FROM FEE_INVOICE fi
GROUP BY fi.status
ORDER BY invoice_count DESC;


-- Q12. Payment method breakdown
SELECT
    pay.payment_method,
    COUNT(pay.payment_id)  AS num_transactions,
    SUM(pay.amount)        AS total_collected,
    AVG(pay.amount)        AS avg_transaction
FROM PAYMENT pay
GROUP BY pay.payment_method
ORDER BY total_collected DESC;


-- Q13. Program + semester fee breakdown
SELECT
    p.program_name,
    fs.semester_no,
    COUNT(fs.fee_type)   AS fee_components,
    SUM(fs.amount)       AS total_semester_fee,
    MAX(fs.amount)       AS highest_component,
    MIN(fs.amount)       AS lowest_component
FROM FEE_STRUCTURE fs
INNER JOIN PROGRAM p ON fs.program_id = p.program_id
GROUP BY p.program_id, p.program_name, fs.semester_no
ORDER BY p.program_name, fs.semester_no;


-- Q14. Student-wise fine summary
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name)  AS student_name,
    COUNT(f.fine_id)    AS total_fines,
    SUM(f.fine_amount)  AS total_fine_amount
FROM STUDENT s
LEFT JOIN FINE f ON f.student_id = s.student_id
GROUP BY s.student_id, s.first_name, s.last_name
ORDER BY total_fine_amount DESC;


-- ══════════════════ SECTION D: HAVING ════════════════════════

-- Q15. Programs jahan outstanding > 30,000
SELECT
    p.program_name,
    COUNT(DISTINCT s.student_id)  AS total_students,
    SUM(fi.balance)               AS total_outstanding
FROM PROGRAM p
INNER JOIN STUDENT     s   ON s.program_id  = p.program_id
INNER JOIN FEE_INVOICE fi  ON fi.student_id = s.student_id
GROUP BY p.program_id, p.program_name
HAVING SUM(fi.balance) > 30000
ORDER BY total_outstanding DESC;


-- Q16. Departments jinmein 2+ students hain
SELECT
    d.dept_name,
    COUNT(DISTINCT s.student_id)  AS total_students,
    SUM(fi.amount_due)            AS total_billed
FROM DEPARTMENT d
INNER JOIN STUDENT     s   ON s.department_id = d.department_id
INNER JOIN FEE_INVOICE fi  ON fi.student_id   = s.student_id
GROUP BY d.department_id, d.dept_name
HAVING COUNT(DISTINCT s.student_id) >= 2
ORDER BY total_students DESC;


-- Q17. Active students — program wise — collection > 50,000
SELECT
    p.program_name,
    COUNT(DISTINCT s.student_id)  AS active_students,
    SUM(fi.amount_paid)           AS total_collected
FROM STUDENT s
INNER JOIN PROGRAM     p   ON s.program_id  = p.program_id
INNER JOIN FEE_INVOICE fi  ON fi.student_id = s.student_id
WHERE s.status = 'Active'
GROUP BY p.program_id, p.program_name
HAVING SUM(fi.amount_paid) > 50000
ORDER BY total_collected DESC;


-- Q18. 2024-2025 scholarships jahan discount > 10,000
SELECT
    sc.scholarship_name,
    sc.discount_type,
    sc.discount_amount,
    COUNT(ss.student_id)  AS students_awarded
FROM SCHOLARSHIP sc
INNER JOIN STUDENT_SCHOLARSHIP ss  ON ss.scholarship_id = sc.scholarship_id
INNER JOIN STUDENT             s   ON ss.student_id     = s.student_id
WHERE ss.academic_year = '2024-2025'
GROUP BY sc.scholarship_id, sc.scholarship_name, sc.discount_type, sc.discount_amount
HAVING sc.discount_amount > 10000
ORDER BY students_awarded DESC;

-- ============================================================
--  END — Total Queries: 18
-- ============================================================
