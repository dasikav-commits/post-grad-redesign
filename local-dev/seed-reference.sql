-- UI-04 fictional reference fixtures only; no passwords or account provisioning.
-- Run after all existing Prisma migrations have completed on the isolated DB.
BEGIN;
DO $$
BEGIN
  IF current_database() <> 'ui036_postgraduate' THEN
    RAISE EXCEPTION 'Only the isolated postgraduate development database is supported';
  END IF;
  IF EXISTS (SELECT 1 FROM "user") OR EXISTS (SELECT 1 FROM application_post_graduate WHERE nic NOT IN ('SYNTHETIC-PG-001','SYNTHETIC-PG-002')) THEN
    RAISE EXCEPTION 'Expected an empty academic database; refusing to modify existing records';
  END IF;
END $$;
INSERT INTO faculty(name) VALUES ('Synthetic Faculty of Applied Sciences') ON CONFLICT(name) DO NOTHING;
INSERT INTO department(name,faculty_id)
SELECT 'Synthetic Research Department',faculty_id FROM faculty WHERE name='Synthetic Faculty of Applied Sciences'
ON CONFLICT(faculty_id,name) DO NOTHING;
INSERT INTO degree_sought(name,level,study_modes,department_id,faculty,department,type)
SELECT 'Synthetic MPhil','MPHIL',ARRAY['FULL_TIME','PART_TIME']::"StudyMode"[],d.department_id,f.name,d.name,'Research'
FROM department d JOIN faculty f USING(faculty_id)
WHERE d.name='Synthetic Research Department' AND f.name='Synthetic Faculty of Applied Sciences'
AND NOT EXISTS (SELECT 1 FROM degree_sought WHERE name='Synthetic MPhil');
INSERT INTO degree_duration(level,mode,years) VALUES
('MPHIL','FULL_TIME',2),('MPHIL','PART_TIME',3),('PHD','FULL_TIME',3),('PHD','PART_TIME',4)
ON CONFLICT(level,mode) DO NOTHING;
-- Fictional application/proposal records intentionally have no linked login.
INSERT INTO application_post_graduate(full_name,name_with_initials,nic,date_of_birth,faculty,department,degree_program,faculty_id,study_mode,duration_years,program_start_year)
SELECT v.full_name,v.initials,v.nic,DATE '1995-01-01',f.name,d.name,'Synthetic MPhil',f.faculty_id,'FULL_TIME',2,2026
FROM (VALUES ('Synthetic Applicant One','S. One','SYNTHETIC-PG-001'),('Synthetic Applicant Two','S. Two','SYNTHETIC-PG-002')) v(full_name,initials,nic)
CROSS JOIN faculty f JOIN department d ON d.faculty_id=f.faculty_id
WHERE f.name='Synthetic Faculty of Applied Sciences' AND d.name='Synthetic Research Department'
AND NOT EXISTS (SELECT 1 FROM application_post_graduate a WHERE a.nic=v.nic);
INSERT INTO applicant_declaration(application_id,declaration_date,status)
SELECT a.application_id,DATE '2026-12-01','PENDING' FROM application_post_graduate a
WHERE a.nic IN ('SYNTHETIC-PG-001','SYNTHETIC-PG-002')
AND NOT EXISTS (SELECT 1 FROM applicant_declaration x WHERE x.application_id=a.application_id);
INSERT INTO research_proposal(application_id,degree_sought_id,title,description)
SELECT a.application_id,d.degree_sought_id,'Synthetic research proposal','Fictional record for local interface testing'
FROM application_post_graduate a CROSS JOIN degree_sought d
WHERE a.nic IN ('SYNTHETIC-PG-001','SYNTHETIC-PG-002') AND d.name='Synthetic MPhil'
AND NOT EXISTS (SELECT 1 FROM research_proposal p WHERE p.application_id=a.application_id);
COMMIT;
