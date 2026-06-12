options obs=100;
/* autoexec: set up mock report data to stand in for the SAS Viya REST API response */
/* The original get_report_path.sas queries /reports/reports and /folders/ancestors  */
/* endpoints. Here we build equivalent in-memory datasets so the macro logic runs.   */

/* mock ds_rpts: as the original script would produce from parsing the reports API   */
data ds_rpts;
    length id $36 name $40 rptID $60 rptPath $100 createdBy $20
           CreatedAt $30 LastModified $30;
    id = 'b1c2d3e4-f001-4001-a001-111111111111'; name = 'Sales Dashboard';
    rptID = '/reports/reports/'||id; createdBy = 'sbjciw';
    CreatedAt = '2021-01-10T08:00:00Z'; LastModified = '2021-03-01T10:00:00Z';
    rptPath = ''; output;

    id = 'b1c2d3e4-f002-4002-a002-222222222222'; name = 'Report 2';
    rptID = '/reports/reports/'||id; createdBy = 'sbjciw';
    CreatedAt = '2021-02-15T09:00:00Z'; LastModified = '2021-03-02T11:00:00Z';
    rptPath = ''; output;

    id = 'b1c2d3e4-f003-4003-a003-333333333333'; name = 'Inventory Report';
    rptID = '/reports/reports/'||id; createdBy = 'analyst1';
    CreatedAt = '2020-11-05T07:00:00Z'; LastModified = '2021-01-20T14:00:00Z';
    rptPath = ''; output;
run;

/* mock folder hierarchy (simulating /folders/ancestors JSON response) */
/* in the real script LIBNAME fldFile json reads this from an HTTP response */
/* ordinal_ancestors 1=deepest (parent folder), 2=grandparent, etc.         */
data work.mock_ancestors_b1c2d3e4_f001;
    length name $40;
    ordinal_ancestors = 2; name = 'SAS Content'; output;
    ordinal_ancestors = 1; name = 'Reports';      output;
run;
data work.mock_ancestors_b1c2d3e4_f002;
    length name $40;
    ordinal_ancestors = 2; name = 'SAS Content'; output;
    ordinal_ancestors = 1; name = 'Shared';       output;
run;
data work.mock_ancestors_b1c2d3e4_f003;
    length name $40;
    ordinal_ancestors = 2; name = 'SAS Content'; output;
    ordinal_ancestors = 1; name = 'Analytics';   output;
run;

%let fullpath=/SAS Content/;
