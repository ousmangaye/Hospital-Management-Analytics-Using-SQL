
CREATE DATABASE hospital_management;
Use hospital_management;

-- 1. Checking some patients
select *
from patients
limit 10;

-- 2. listing all Doctors ordered by experience
select *
from doctors
order by years_experience desc;

-- 3. listing all female patients with insurance
select first_name, last_name, gender, insurance_provider
from patients
where gender = 'F'
AND insurance_provider IS NOT NULL;

-- 4. Counting how many patients there is
select count(*) As total_patients
from patients;

-- 5. Counting appointments by status
select status, count(*) As num_of_appointments
from appointments
group by status;

-- 6. Calculating Total Revenue received
select sum(amount) As total_revenue
from billing
where payment_status = 'Paid';

-- 7. Calculating Revenue per day
select bill_date, sum(amount) As daily_revenue
from billing
where payment_status = 'Paid'
group by bill_date
order by bill_date;

-- 8. Calculating Revenue per payment method
select payment_method,
	   count(*) As num_bill_pmt,
       sum(amount) As total_revenue,
       avg(amount) As avg_bill_amount
from billing
where payment_status = 'Paid'
group by payment_method
order by total_revenue desc;

-- 9. Calculation Profit per treatment type
select t.treatment_type,
	   count(*) as num_treatment_types,
       sum(b.amount) as total_billed,
       sum(t.cost) as total_cost,
       sum(b.amount - t.cost) as estimated_profit
from treatments t
join billing b
 on t.treatment_id = b.treatment_id
where b.payment_status = "Paid"
group by t.treatment_type
order by estimated_profit desc;

-- 10. Revenue per Doctor
select d.doctor_id,
	   d.first_name,
       d.last_name,
       d.specialization,
       sum(b.amount) as total_revenue_generated
from doctors d
join appointments a
 on d.doctor_id = a.doctor_id
join treatments t
 on a.appointment_id = t.appointment_id
join billing b
 on t.treatment_id = b.treatment_id
where payment_status = 'Paid'
group by d.doctor_id, d.first_name, d.last_name, d.specialization
order by total_revenue_generated desc;

-- 11. List of Patients with Paid Vs Unpaid Bills in one result
-- Paid
select b.patient_id,
       'Paid' as bill_status,
       b.bill_id,
       b.amount,
       b.bill_date
from billing b
where b.payment_status = 'Paid'
Union
-- Unpaid
select b.patient_id,
       'Unpaid' as bill_status,
       b.bill_id,
       b.amount,
       b.bill_date
from billing b
where b.payment_status IN ('Pending', 'Unpaid')
order by patient_id, bill_date;

-- 12. Combining completed and cancelled appointment in one list
select appointment_id,
       patient_id,
       doctor_id
       appointment_date,
       status
from appointments 
where status = 'Completed'
Union
select appointment_id,
       patient_id,
       doctor_id
       appointment_date,
       status
from appointments 
where status = 'Cancelled'
order by appointment_date;


-- 13. Rank doctors by revenue using a window function
select doctor_id,
	   first_name,
       last_name,
       total_revenue,
       Rank () Over (order by total_revenue desc) as revenue_rank
from 
	(select d.doctor_id,
		    d.first_name,
            last_name,
            sum(b.amount) as total_revenue
	from doctors d
    join appointments a on d.doctor_id = a.doctor_id
    join treatments t on a.appointment_id = t.appointment_id
    join billing b on t.treatment_id = b.treatment_id
    where b.payment_status = 'Paid'
    group by d.doctor_id, d.first_name, d.last_name
) as doctor_revenue;


-- 14. Appointments with Patient Name
select a.appointment_id,
	   a.appointment_date,
       a.appointment_time,
       a.status,
       p.first_name as patient_first_name,
       p.last_name as patient_last_name
from appointments a
join patients p
on p.patient_id = a.patient_id
order by a.appointment_date, a.appointment_time;

-- 15. Number of Appointments per Doctor
select d.doctor_id,
       d.first_name,
       d.last_name,
       d.specialization,
       count(*) as total_appointments
from doctors d
join appointments a
on a.doctor_id = d.doctor_id
group by d. doctor_id, d.first_name, d.last_name, d.specialization
order by total_appointments desc;

-- 16. List of Appointments with doctor's name and specialization
select a.appointment_id,
	   a.appointment_date,
       a.appointment_time,
       a.status,
       d.first_name,
       d.last_name
from appointments a
join doctors d
on d.doctor_id = a.doctor_id
order by a.appointment_date, a.appointment_time;

-- 17. Treatments per Appointment
select t.treatment_id,
	   t.treatment_type,
       t.treatment_date,
       t.cost,
       t.appointment_id
from treatments t
order by t.treatment_date, t.cost;

-- 18. Calculating Patient Age
select patient_id,
	   first_name,
       last_name,
       date_of_birth,
       timestampdiff(
		year, 
        str_to_date(date_of_birth, '%m/%d/%Y'), curdate()
        ) as age
from patients;

