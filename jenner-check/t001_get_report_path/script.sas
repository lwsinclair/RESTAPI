/* Adapted from get_report_path.sas                                                */
/* Original: queries SAS Viya /reports/reports and /folders/ancestors REST APIs,   */
/* then assembles the folder path for each report using the save_VA_Report_Path    */
/* macro. Adapted here: PROC HTTP calls replaced with mock datasets in autoexec;   */
/* the macro path-building logic (SQL + DATA step) runs unchanged.                 */

%MACRO save_VA_Report_Path(reportURI);
    %let locURI = &reportURI;

    /* In original: PROC HTTP + LIBNAME fldFile json reads folder hierarchy.       */
    /* Here we select the pre-built mock ancestors table for this report URI.       */
    %if %trim(&locURI) = b1c2d3e4-f001-4001-a001-111111111111 %then %do;
        data fldFile_ancestors; set work.mock_ancestors_b1c2d3e4_f001; run;
    %end;
    %else %if %trim(&locURI) = b1c2d3e4-f002-4002-a002-222222222222 %then %do;
        data fldFile_ancestors; set work.mock_ancestors_b1c2d3e4_f002; run;
    %end;
    %else %do;
        data fldFile_ancestors; set work.mock_ancestors_b1c2d3e4_f003; run;
    %end;

    /* generate the path from the returned folders — same logic as original */
    proc sql noprint;
        select name into :fldname separated by '/'
        from fldFile_ancestors
        order by ordinal_ancestors desc;
    quit;

    data tmpsave;
        length cc $ 36;
        set ds_rpts;
        cc = "&locURI";
        if trim(id) = trim(cc) then
            rptPath = resolve('&fullpath.&fldname.');
        drop cc;
    run;

    data ds_rpts;
        set tmpsave;
    run;

%MEND save_VA_Report_Path;


/* call the macro for each report (original uses call execute for dynamic dispatch) */
DATA _null_;
    set ds_rpts;
    call execute('%save_VA_Report_Path('||id||')');
RUN;

/* final output — same as original */
PROC PRINT data=ds_rpts;
    var rptPath name rptID createdBy CreatedAt LastModified;
RUN;
