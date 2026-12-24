/*
    get-repest-estimate.do

    Purpose: define get_repest_estimate, which reads one coefficient and its
             standard error from the last repest regression.
    Input:   name of the regressor and repest's e(b) and e(V)
    Returns: r(estimate) and r(std_error)
*/

capture program drop get_repest_estimate
program define get_repest_estimate, rclass
    args regressor

    tempname coefficients variances
    matrix `coefficients' = e(b)
    matrix `variances'    = e(V)

    * repest adds equation names; drop them to match on the variable alone
    matrix coleq `coefficients' = _
    local column = colnumb(`coefficients', "`regressor'")

    if (missing(`column')) {
        display as error "`regressor' not found in the repest output"
        matrix list `coefficients'
        exit 498
    }

    return scalar estimate  = `coefficients'[1, `column']
    return scalar std_error = sqrt(`variances'[`column', `column'])
end
