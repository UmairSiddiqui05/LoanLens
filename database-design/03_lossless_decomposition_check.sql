DROP TABLE IF EXISTS Reconstructed CASCADE;

CREATE TABLE Reconstructed AS
SELECT
    la.as_of_year,
    la.respondent_id,
    ag.agency_name,
    ag.agency_abbr,
    la.agency_code,
    lt.loan_type_name,
    la.loan_type,
    pt.property_type_name,
    la.property_type,
    lp.loan_purpose_name,
    la.loan_purpose,
    oo.owner_occupancy_name,
    la.owner_occupancy,
    la.loan_amount_000s,
    pre.preapproval_name,
    la.preapproval,
    act.action_taken_name,
    la.action_taken,
    m.msamd_name,
    m.msamd,
    st.state_name,
    st.state_abbr,
    st.state_code,
    c.county_name,
    c.county_code,
    loc.census_tract_number,
    ea.ethnicity_name AS applicant_ethnicity_name,
    la_app.applicant_ethnicity AS applicant_ethnicity,
    cea.ethnicity_name AS co_applicant_ethnicity_name,
    la_co.co_applicant_ethnicity,
    ar1.race_name AS applicant_race_name_1,
    ar1.race_code AS applicant_race_1,
    ar2.race_name AS applicant_race_name_2,
    ar2.race_code AS applicant_race_2,
    ar3.race_name AS applicant_race_name_3,
    ar3.race_code AS applicant_race_3,
    ar4.race_name AS applicant_race_name_4,
    ar4.race_code AS applicant_race_4,
    ar5.race_name AS applicant_race_name_5,
    ar5.race_code AS applicant_race_5,
    cr1.race_name AS co_applicant_race_name_1,
    cr1.race_code AS co_applicant_race_1,
    cr2.race_name AS co_applicant_race_name_2,
    cr2.race_code AS co_applicant_race_2,
    cr3.race_name AS co_applicant_race_name_3,
    cr3.race_code AS co_applicant_race_3,
    cr4.race_name AS co_applicant_race_name_4,
    cr4.race_code AS co_applicant_race_4,
    cr5.race_name AS co_applicant_race_name_5,
    cr5.race_code AS co_applicant_race_5,
    sa.sex_name AS applicant_sex_name,
    la_app.applicant_sex,
    sc.sex_name AS co_applicant_sex_name,
    la_co.co_applicant_sex,
    la_app.applicant_income_000s,
    pct.purchaser_type_name,
    la.purchaser_type,
    dr1.denial_reason_name AS denial_reason_name_1,
    la.denial_reason_1,
    dr2.denial_reason_name AS denial_reason_name_2,
    la.denial_reason_2,
    dr3.denial_reason_name AS denial_reason_name_3,
    la.denial_reason_3,
    la.rate_spread,
    hs.hoepa_status_name,
    la.hoepa_status,
    ls.lien_status_name,
    la.lien_status,
    es.edit_status_name,
    la.edit_status,
    la.sequence_number,
    loc.population,
    loc.minority_population,
    loc.hud_median_family_income,
    loc.tract_to_msamd_income,
    loc.number_of_owner_occupied_units,
    loc.number_of_1_to_4_family_units,
    la.application_date_indicator

FROM Loan_Application la
LEFT JOIN Agency ag ON la.agency_code = ag.agency_code
LEFT JOIN Loan_Type lt ON la.loan_type = lt.loan_type
LEFT JOIN Property_Type pt ON la.property_type = pt.property_type
LEFT JOIN Loan_Purpose lp ON la.loan_purpose = lp.loan_purpose
LEFT JOIN Owner_Occupancy oo ON la.owner_occupancy = oo.owner_occupancy
LEFT JOIN Preapproval pre ON la.preapproval = pre.preapproval
LEFT JOIN Action_Taken act ON la.action_taken = act.action_taken
LEFT JOIN Purchaser_Type pct ON la.purchaser_type = pct.purchaser_type
LEFT JOIN HOEPA_Status hs ON la.hoepa_status = hs.hoepa_status
LEFT JOIN Lien_Status ls ON la.lien_status = ls.lien_status
LEFT JOIN Edit_Status es ON la.edit_status = es.edit_status
LEFT JOIN Location loc ON la.location_id = loc.location_id
LEFT JOIN Msamd m ON loc.msamd = m.msamd
LEFT JOIN State st ON loc.state_code = st.state_code
LEFT JOIN County c ON loc.county_code = c.county_code
LEFT JOIN Applicant la_app ON la.applicant_id = la_app.applicant_id
LEFT JOIN Ethnicity ea ON la_app.applicant_ethnicity = ea.ethnicity_code
LEFT JOIN Sex sa ON la_app.applicant_sex = sa.sex_code
LEFT JOIN Co_Applicant la_co ON la.co_applicant_id = la_co.co_applicant_id
LEFT JOIN Ethnicity cea ON la_co.co_applicant_ethnicity = cea.ethnicity_code
LEFT JOIN Sex sc ON la_co.co_applicant_sex = sc.sex_code
LEFT JOIN Denial_Reason dr1 ON la.denial_reason_1 = dr1.denial_reason_code
LEFT JOIN Denial_Reason dr2 ON la.denial_reason_2 = dr2.denial_reason_code
LEFT JOIN Denial_Reason dr3 ON la.denial_reason_3 = dr3.denial_reason_code

LEFT JOIN (
    SELECT ar.applicant_id, ar.race_code, r.race_name
    FROM Applicant_Race ar JOIN Race r ON ar.race_code = r.race_code
    WHERE ar.race_order = 1
) ar1 ON ar1.applicant_id = la.applicant_id

LEFT JOIN (
    SELECT ar.applicant_id, ar.race_code, r.race_name
    FROM Applicant_Race ar JOIN Race r ON ar.race_code = r.race_code
    WHERE ar.race_order = 2
) ar2 ON ar2.applicant_id = la.applicant_id

LEFT JOIN (
    SELECT ar.applicant_id, ar.race_code, r.race_name
    FROM Applicant_Race ar JOIN Race r ON ar.race_code = r.race_code
    WHERE ar.race_order = 3
) ar3 ON ar3.applicant_id = la.applicant_id

LEFT JOIN (
    SELECT ar.applicant_id, ar.race_code, r.race_name
    FROM Applicant_Race ar JOIN Race r ON ar.race_code = r.race_code
    WHERE ar.race_order = 4
) ar4 ON ar4.applicant_id = la.applicant_id

LEFT JOIN (
    SELECT ar.applicant_id, ar.race_code, r.race_name
    FROM Applicant_Race ar JOIN Race r ON ar.race_code = r.race_code
    WHERE ar.race_order = 5
) ar5 ON ar5.applicant_id = la.applicant_id

LEFT JOIN (
    SELECT cr.co_applicant_id, cr.race_code, r.race_name
    FROM Co_Applicant_Race cr JOIN Race r ON cr.race_code = r.race_code
    WHERE cr.race_order = 1
) cr1 ON cr1.co_applicant_id = la.co_applicant_id

LEFT JOIN (
    SELECT cr.co_applicant_id, cr.race_code, r.race_name
    FROM Co_Applicant_Race cr JOIN Race r ON cr.race_code = r.race_code
    WHERE cr.race_order = 2
) cr2 ON cr2.co_applicant_id = la.co_applicant_id

LEFT JOIN (
    SELECT cr.co_applicant_id, cr.race_code, r.race_name
    FROM Co_Applicant_Race cr JOIN Race r ON cr.race_code = r.race_code
    WHERE cr.race_order = 3
) cr3 ON cr3.co_applicant_id = la.co_applicant_id

LEFT JOIN (
    SELECT cr.co_applicant_id, cr.race_code, r.race_name
    FROM Co_Applicant_Race cr JOIN Race r ON cr.race_code = r.race_code
    WHERE cr.race_order = 4
) cr4 ON cr4.co_applicant_id = la.co_applicant_id

LEFT JOIN (
    SELECT cr.co_applicant_id, cr.race_code, r.race_name
    FROM Co_Applicant_Race cr JOIN Race r ON cr.race_code = r.race_code
    WHERE cr.race_order = 5
) cr5 ON cr5.co_applicant_id = la.co_applicant_id;
