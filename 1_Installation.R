
# ==========================================================================================================
# === Installation =========================================================================================
# ==========================================================================================================

# PBS Inverts Nanaimo, 11 - 12 Feb 2025
# Tom Carruthers
# tom@bluematterscience.com
# www.openMSE.com, www.bluematterscience.com, www.harveststrategies.org


# --- Notes --------------------------------------------------------------------

# Below are the steps required to install all software and R packages for
# the PBS inverts workshop.


# --- A --- Software -----------------------------------------------------------

# Install the latest versions of R and RStudio:
# DFO computers install latest versions of R and "R-Studio" from Software Centre

browseURL('https://cloud.r-project.org')    # R statistical software (v4.4.2)
browseURL('https://posit.co/downloads/')    # RStudio R editor (2024.12.0)

# Install Rtools, if not already installed
#DFO computers can install "RTools" from the Software Centre

browseURL ('https://cran.r-project.org/bin/windows/Rtools/')


# --- B --- Basic Installation -------------------------------------------------

install.packages('remotes')
install.packages('openMSE') # may take a few minutes
remotes::install_github('blue-matter/MSEtool') # very latest version of MSEtool



# --- C --- Check Basic Installation -------------------------------------------

packageVersion('openMSE') # should be '1.0.1'
packageVersion('MSEtool') # should be '3.7.9999'
packageVersion('SAMtool') # should be '1.8.0'

library(openMSE)     # load library for testing
setup()              # initiate a cluster for parallel computing
MSE <- runMSE(MPs=c("AvC", "matlenlim")) # run test MSE calculations
plot(MSE)            # plot test results

# if the plots appear, everything is working correctly!
# if the plots do not appear, please send a screenshot of the error messages
# and any other information to Adrian: adrian@bluematterscience.com



# --- D --- Inverts R Packages -------------------------------------------------


install.packages(c('snow', 'snowfall'))         # dependencies

# If you are asked to update packages, select 3: none.
remotes::install_github(c('blue-matter/Inverts',# GitHub Inverts package
                   'blue-matter/Inverts.GD',    # Geoduck
                   'blue-matter/Inverts.MC',    # Manila Clam
                   'blue-matter/Inverts.GSU',   # Green Sea Urchin
                   'blue-matter/Inverts.RSC'))  # Giant Red Sea Cucumber


# === END =================================================================================================


