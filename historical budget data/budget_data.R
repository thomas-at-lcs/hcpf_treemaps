
library(tidyverse)
setwd("S:/LCS/Teams/ECON/#STAFF/Thomas/10_Database Backend/historical budget data")


stacked = NULL
for(file in dir()) {
  if(grepl("csv", file)) {
    df = read_csv(file, col_types = cols(Textbox15 = col_character()))
    df$fiscal_year = gsub(".*\\(|).*", "", file)
    print(names(df))
    stacked = rbind(stacked, df)
  }
}

xx = stacked |>
  filter(!grepl("^Textbox9", Textbox9)) |>
  rename(
    fiscal_year = fiscal_year,
    department = Textbox9,
    division = Textbox22,
    sub_division = Textbox24,
    sub_sub_division = Textbox13,
    sub_sub_sub_division = Textbox26,
    line_item = Textbox28,
    tabor_status = FundType_ID1,
    amount = Textbox15
  ) |>
  select(-Textbox42) |>
  mutate(amount = as.numeric(gsub(",|\\)", "", sub("\\(", "-", amount)))) |>
  filter(amount != 0)

library(odbc)
library(DBI)
add_table_to_sql <- function(table_name, table, schema_name = "source") {
  con = dbConnect(odbc(), "Greenspan")
  dbGetQuery(con, "USE Greenspan")
  sql_name = Id(schema = schema_name, table = table_name)
  dbWriteTable(con, value = table, name = sql_name, overwrite = TRUE)
  paste(table_name, "added succesfully") |> message()
  dbDisconnect(con)
}

# for(ii in 1:10) {
#   xx |>
#     filter(
#       department == zz$department[ii],
#       division == zz$division[ii]
#     ) |>
#     group_by(fiscal_year, line_item) |>
#     summarise(amount = sum(amount) / 1000000) |>
#     pivot_wider(names_from = fiscal_year, values_from = amount) |>
#     filter(`25-26` > 1 & !is.na(`25-26`)) |>
#     arrange(line_item) |>
#     print()
# }


add_table_to_sql("jbc_general_fund_budget_line_items", xx)

