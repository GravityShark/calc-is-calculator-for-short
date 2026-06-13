to be used with [splinter](https://github.com/RRed3776/Splinter/) exported data
for 3 or more groups being compared using anova

## r dependencies

- agricolae
- car
- dplyr
- effectsize
- ggplot2
- lubridate

## how to use for nubs

1. install [rstudio](https://posit.co/products/open-source/rstudio) cause its
   the easiest to use - you can install it how you want but i personally use
   nixos so i just do `nix-shell`
2. install all the libraries
   - if you try to run it should just prompt you to install them and you can
     install with a single click
   - using my nix-shell it installs that for me
3. load a csv
   - just open the csv diretly into rstudio
   - and then add it to the column of csv's (its named data)
4. just rip it, or like press source file on the top ish section
   - use the arrows on the plot area to cycle between all generated plots

## todo maybe idk

- like just make it automatically pick the type of statistical analysis it
  should use depending on what data you give it (if its only 2 types use a
  t,test or if unequal variances use a different anova or like fix if theres
  missing values in the anova. and if the data is not normal then use a non
  parametric test)
