/* Adapted from report_transform_datasource.sas                                       */
/* Original: POSTs to SAS Viya /reportTransforms/dataMappedReports with a JSON body   */
/* that replaces a report's data source (CARS → CARS_NEW), then queries the response  */
/* for errors and messages using PROC SQL against tranFile.alldata.                    */
/* Adapted here: PROC HTTP and the initial PUT call replaced with mock alldata dataset */
/* built in autoexec; the response-inspection PROC SQL steps run unchanged.           */

/* -- In the original script, LIBNAME tranFile json points to the HTTP response file. */
/* -- Here we read directly from work.tranFile_alldata (same columns: p1, p2, value).*/

/* check if there is error from the transform — same query pattern as original */
proc sql;
    select p1, p2, value
    from work.tranFile_alldata
    where p1="errorMessages";
quit;

/* check the messages from the transform — same query pattern as original */
proc sql;
    select p1, p2, value
    from work.tranFile_alldata
    where p1="messages";
quit;

/* print the full response alldata rows — same as original */
data _null_;
    set work.tranFile_alldata;
    put p1= p2= value=;
run;

/* print result metadata (report URI and name from transform response) */
proc sql;
    select p1, value
    from work.tranFile_alldata
    where p1 in ('resultReportUri', 'resultReportName');
quit;
