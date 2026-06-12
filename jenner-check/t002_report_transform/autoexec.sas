options obs=100;
/* autoexec: mock the SAS Viya reportTransforms REST API response                    */
/* Original report_transform_datasource.sas POSTs to /reportTransforms/dataMappedReports  */
/* and queries tranFile.alldata for errors/messages.                                      */
/* Here we create equivalent alldata-style datasets to exercise the PROC SQL logic.       */

/* SAS JSON LIBNAME engine parses responses into an alldata view with columns            */
/* (p1, p2, value). We mock that structure for error and message inspection.             */
data tranFile_alldata;
    length p1 $40 p2 $40 value $200;
    /* mock: no errors */
    p1='errorMessages'; p2='count';   value='0';         output;
    /* mock: informational messages from transform */
    p1='messages';      p2='ordinal'; value='1';         output;
    p1='messages';      p2='text';
        value='Data source mapping completed successfully.'; output;
    p1='messages';      p2='ordinal'; value='2';         output;
    p1='messages';      p2='text';
        value='Replaced 3 column labels in result report.'; output;
    /* mock: result report info */
    p1='resultReportUri'; p2='';
        value='/reports/reports/abc123de-0000-0000-0000-000000000001'; output;
    p1='resultReportName'; p2='';
        value='Transformed Report 1'; output;
run;
