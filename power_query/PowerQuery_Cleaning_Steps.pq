// =====================================================================
//  UK Train Rides - Data Cleaning in Power BI (Power Query M)
//  Part 1: Data Cleaning & Preprocessing
//
//  HOW TO USE:
//   1) Power BI Desktop > Get Data > Blank Query
//   2) Home > Advanced Editor > delete everything > paste this whole file
//   3) Change the file path in the "Source" line to where railway.csv is on your PC
//   4) Done > rename the query to "Railway" > Close & Apply
//  Every step has a clear name, so it shows up nicely under "Applied Steps".
//  The result is the same as the Python notebook (railway_clean.csv).
// =====================================================================
let
    // ---------- 1. Load raw data ----------
    Source = Csv.Document(
        File.Contents("C:\Data\railway.csv"),
        [Delimiter = ",", Columns = 18, Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),

    // ---------- 2. Trim spaces in text columns ----------
    #"Trimmed Text" = Table.TransformColumns(
        #"Promoted Headers",
        List.Transform(
            {"Purchase Type", "Payment Method", "Railcard", "Ticket Class", "Ticket Type",
             "Departure Station", "Arrival Destination", "Journey Status", "Reason for Delay", "Refund Request"},
            each {_, Text.Trim, type text}
        )
    ),

    // ---------- 3. Handle missing values ----------
    // Railcard empty = passenger has no railcard
    #"Filled Railcard" = Table.ReplaceValue(#"Trimmed Text", "", "No Railcard", Replacer.ReplaceValue, {"Railcard"}),
    // Reason for Delay empty = journey was On Time
    #"Filled Delay Reason" = Table.ReplaceValue(#"Filled Railcard", "", "No Delay", Replacer.ReplaceValue, {"Reason for Delay"}),
    // Actual Arrival Time empty = journey was Cancelled -> left empty (becomes null in the type step)

    // ---------- 4. Standardise delay reasons (8 labels -> 5) ----------
    #"Standardised Delay Reason" = Table.TransformColumns(
        #"Filled Delay Reason",
        {{"Reason for Delay", each
            if _ = "Signal failure" then "Signal Failure"
            else if _ = "Weather Conditions" then "Weather"
            else if _ = "Staffing" then "Staff Shortage"
            else _, type text}}
    ),

    // ---------- 5. Set data types ----------
    #"Changed Types" = Table.TransformColumnTypes(
        #"Standardised Delay Reason",
        {
            {"Transaction ID", type text},
            {"Date of Purchase", type date},
            {"Time of Purchase", type time},
            {"Price", Int64.Type},
            {"Date of Journey", type date},
            {"Departure Time", type time},
            {"Arrival Time", type time},
            {"Actual Arrival Time", type time}
        },
        "en-GB"
    ),

    // ---------- 6. Full date-times + overnight journey fix ----------
    #"Added Purchase DateTime" = Table.AddColumn(#"Changed Types", "Purchase DateTime",
        each [Date of Purchase] & [Time of Purchase], type datetime),
    #"Added Departure DateTime" = Table.AddColumn(#"Added Purchase DateTime", "Departure DateTime",
        each [Date of Journey] & [Departure Time], type datetime),
    #"Added Arrives Next Day" = Table.AddColumn(#"Added Departure DateTime", "Arrives Next Day",
        each [Arrival Time] < [Departure Time], type logical),
    #"Added Scheduled Arrival DateTime" = Table.AddColumn(#"Added Arrives Next Day", "Scheduled Arrival DateTime",
        each ([Date of Journey] & [Arrival Time]) + (if [Arrives Next Day] then #duration(1, 0, 0, 0) else #duration(0, 0, 0, 0)),
        type datetime),
    #"Added Actual Arrival DateTime" = Table.AddColumn(#"Added Scheduled Arrival DateTime", "Actual Arrival DateTime",
        each if [Actual Arrival Time] = null then null
             else let a = [Date of Journey] & [Actual Arrival Time]
                  in if a < [Departure DateTime] then a + #duration(1, 0, 0, 0) else a,
        type nullable datetime),

    // ---------- 7. Feature engineering ----------
    #"Added Route" = Table.AddColumn(#"Added Actual Arrival DateTime", "Route",
        each [Departure Station] & " - " & [Arrival Destination], type text),
    #"Added Journey Duration" = Table.AddColumn(#"Added Route", "Journey Duration (min)",
        each Duration.TotalMinutes([Scheduled Arrival DateTime] - [Departure DateTime]), Int64.Type),
    #"Added Delay" = Table.AddColumn(#"Added Journey Duration", "Delay (min)",
        each if [Actual Arrival DateTime] = null then null
             else Duration.TotalMinutes([Actual Arrival DateTime] - [Scheduled Arrival DateTime]),
        type nullable number),
    #"Added Data Quality Flag" = Table.AddColumn(#"Added Delay", "Data Quality Flag",
        each if [Journey Status] = "Delayed" and [#"Delay (min)"] = 0 then "Delayed - 0 min recorded" else "OK", type text),
    #"Added Days Booked In Advance" = Table.AddColumn(#"Added Data Quality Flag", "Days Booked In Advance",
        each Duration.Days([Date of Journey] - [Date of Purchase]), Int64.Type),
    #"Added Booking Window" = Table.AddColumn(#"Added Days Booked In Advance", "Booking Window",
        each if [Days Booked In Advance] = 0 then "Same Day"
             else if [Days Booked In Advance] = 1 then "1 Day"
             else if [Days Booked In Advance] <= 7 then "2-7 Days"
             else "8+ Days", type text),
    #"Added Journey Year" = Table.AddColumn(#"Added Booking Window", "Journey Year",
        each Date.Year([Date of Journey]), Int64.Type),
    #"Added Journey Month" = Table.AddColumn(#"Added Journey Year", "Journey Month",
        each Date.Month([Date of Journey]), Int64.Type),
    #"Added Journey Month Name" = Table.AddColumn(#"Added Journey Month", "Journey Month Name",
        each Date.MonthName([Date of Journey], "en-US"), type text),
    #"Added Journey Weekday" = Table.AddColumn(#"Added Journey Month Name", "Journey Weekday",
        each Date.DayOfWeekName([Date of Journey], "en-US"), type text),
    #"Added Is Weekend" = Table.AddColumn(#"Added Journey Weekday", "Is Weekend",
        each Date.DayOfWeek([Date of Journey], Day.Monday) >= 5, type logical),
    #"Added Departure Hour" = Table.AddColumn(#"Added Is Weekend", "Departure Hour",
        each Time.Hour([Departure Time]), Int64.Type),
    #"Added Time of Day" = Table.AddColumn(#"Added Departure Hour", "Time of Day",
        each if [Departure Hour] <= 5 then "Night"
             else if [Departure Hour] <= 11 then "Morning"
             else if [Departure Hour] <= 16 then "Afternoon"
             else "Evening", type text),
    // Peak = weekdays 06:00-08:00 and 16:00-18:00 (from the data dictionary)
    #"Added Is Peak" = Table.AddColumn(#"Added Time of Day", "Is Peak",
        each not [Is Weekend] and List.Contains({6, 7, 16, 17}, [Departure Hour]), type logical),
    #"Added Is Disrupted" = Table.AddColumn(#"Added Is Peak", "Is Disrupted",
        each [Journey Status] = "Delayed" or [Journey Status] = "Cancelled", type logical),
    #"Added Refund Flag" = Table.AddColumn(#"Added Is Disrupted", "Refund Flag",
        each if [Refund Request] = "Yes" then 1 else 0, Int64.Type)
in
    #"Added Refund Flag"
