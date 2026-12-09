# Annex: Number of records by interview date and by state

[← Back to README](../README.md) · [← Previous](rq3-mind-body.md)

> The code on this page uses the packages and the `wquantile()` helper loaded in the
> [Setup](../README.md#setup) section of the README.

### Records by interview year and month

`iyear` and `imonth` are the year and month of the interview. Although this is the 2013 survey, some interviews took place in January–March 2014, so both years appear.


``` r
brfss2013 %>%
  filter(!is.na(iyear), !is.na(imonth)) %>%
  count(iyear, imonth) %>%
  mutate(year_month = factor(paste(iyear, imonth, sep = "-"),
                             levels = paste(iyear, imonth, sep = "-"))) %>%
  ggplot(aes(x = year_month, y = n, fill = iyear)) +
  geom_col() +
  scale_y_continuous(labels = scales::comma) +
  labs(x = "Interview year-month", y = "Number of rows", fill = "Year",
       title = "Number of records by interview year and month") +
  theme(axis.text.x = element_text(angle = 90, hjust = 1, vjust = 0.5))
```

![plot of chunk annex-rows-by-year-month](../figures/annex-rows-by-year-month-1.png)

### Records by state

`X_state` is the state FIPS code, stored as the state name. Two rows carry invalid codes ("0" and "80") and are kept here so that every row is counted.


``` r
brfss2013 %>%
  filter(!is.na(X_state)) %>%
  count(X_state) %>%
  ggplot(aes(x = reorder(X_state, n), y = n)) +
  geom_col() +
  coord_flip() +
  scale_y_continuous(labels = scales::comma) +
  labs(x = "State", y = "Number of rows",
       title = "Number of records by state") +
  theme(axis.text.y = element_text(size = 7))
```

![plot of chunk annex-rows-by-state](../figures/annex-rows-by-state-1.png)

---

[← Back to README](../README.md) · [← Previous](rq3-mind-body.md)
