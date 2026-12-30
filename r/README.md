# semestra for R

Credit-weighted GPA and CGPA, CGPA to percentage rules of Indian universities, and Early Decision admission counts for 54 US colleges. No dependencies.

```r
library(semestra)

gpa(c("A-", "B+", "A", "P"), credits = c(4, 4, 3, 1))
#> [1] 3.636364

gpa_needed(2.8, 60, target = 3, remaining = 15)
#>   needed reachable
#> 1    3.8      TRUE

# The same 8.2 CGPA under two schemes of one university
cgpa_to_percentage(8.2, "vtu_2022")
#> [1] 82
cgpa_to_percentage(8.2, "vtu_2021")
#> [1] 74.5

cgpa_rules[cgpa_rules$rule == "vtu_2021", c("quote", "document")]
```

Every conversion rule is stored with its quoted clause, the document it comes from and the date it was read. Rules differ by programme and year, so check `applies_to`. For an official percentage, ask your university.

`data-raw` in the source repository holds the CSV files and the script that builds the data.

MIT licence. Maintained by [Knwdle](https://knwdle.com). Written with the help of an AI agent and tested.
