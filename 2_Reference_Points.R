
# ==========================================================================================================
# === 2. Calculate Reference Points ========================================================================
# ==========================================================================================================

# PBS Nanaimo, 11- 12 Feb 2025
# Tom Carruthers
# tom@bluematterscience.com
# www.openMSE.com, www.bluematterscience.com, www.harveststrategies.org


# --- Notes --------------------------------------------------------------------

# This script provides greater detail on the calculation of fishery reference
# points including

# 2.1  Making a historical fishery reconstruction
# 2.2  Using the Inverts functions to visualize reference points
# 2.3  Comparing reference points among stocks / regions
# 2.4  Working with raw simulation output
# 2.5  Advanced use of operating models
# 2.6  Reference Point Calculator



# --- Libraries ----------------------------------------------------------------

library(openMSE)
library(Inverts)
library(Inverts.GSU)
library(Inverts.GD)
library(Inverts.MC)



# --- 2.1 --- Make a historical reconstruction  --------------------------------

objs('In')                              # What input objects do we have?
about(In.MC.C)                          # Some info about manila clam CMA C
?cond.MC                                # Info on the GSU conditioning approach

fit.MC.C = cond.MC(In.MC.C, sims = 24)  # Fit using the decicated RCM function
plot(fit.MC.C)                          # Plot the fit of the model

 Hist.MC.C = Simulate(fit.MC.C@OM)       # The historical reconstruction
class(Hist.MC.C)                        # what class is this object?
  class?Hist                              # Find out more about Hist objects

# Q: From looking at the fit to the model and the fitted model predictions,
#    what can we already say about likely stock status?


# --- 2.2 --- Use Inverts functions to visualize reference points --------------

?Ref.Points                       # Find out more about the Ref.Points function
RP.MC.C = Ref.Points(Hist.MC.C)   # Plot reference poinns and store output
ST.MC.C = Status(Hist.MC.C)       # Create the status histograms
DFO_status(Hist.MC.C)             # Plot a DFO status figure

# Q: How are the model simulations distributed with respect to F and biomass
#    and why is this?

# Q: What other figures / diagnostics would you like to see in a final package?



# --- 2.3 --- Compare among regions --------------------------------------------

Ins = list(In.MC.C, In.MC.D, In.MC.E, In.MC.F)  # A list of input objects
Fits = lapply(Ins, cond.MC, sims=24)            # A list of fitted OMs
Hists = lapply(Fits, function(x)Simulate(x@OM)) # A list of Hist objects
DFO_status_comp(Hists)                          # A comparative status plot

# Q: Which region has the worst status? How certain are we? Does the picture
#    change with a larger number of simulations?

# Q: Which is being managed best ;) ?



# --- 2.4 --- Working with raw simulation output -------------------------------

all_refs = Hist.MC.C@Ref$ReferencePoints        # The table of reference points
write.csv(all_refs,"C:/temp/Refs.MC.C")         # Store these somewhere

SBiomass_by_area = Hist.MC.C@TSdata$SBiomass    # Spawning biomass in two areas
SBiomass = apply(SBiomass_by_area,1:2,sum)      # summed over areas
SSBMSY = Hist.MC.C@Ref$ReferencePoints$SSBMSY   # SSBMSY by simulation
SSB_SSBMSY =  SBiomass / SSBMSY                 # Status
matplot(t(SSB_SSBMSY),type='l',ylim=c(0,5))     # Plot

# Q: What reference points / quantities would you like to be able to extract?



# --- 2.5 --- Advanced ---------------------------------------------------------

# Do the same as 1.4 but for biomass relative to B0

# Q: Does the estimate of status differ compared with the BMSY reference point
#    and how?



# --- 2.6 --- Advanced ---------------------------------------------------------

# Save an operating model (fit@OM) and examine it using
# Reference Point Calculator (RPC): https://shiny.bluematterscience.com/app/rpc

# Alternatively download the package from github
remotes::install_github('blue-matter/RPC')

# And try some of the built-in plots

library(RPC)
hist_bio(Hist.MC.C)
LRP_FMSY(Hist.MC.C)
LRP_SPR(Hist.MC.C)
LRP_R(Hist.MC.C)
LRP_50Rmax(Hist.MC.C)
LRP_SP(Hist.MC.C)

# Q: Can you find a metric that you think indicates that your chosen stock is
#    below the biological limit refernece point?



# === END =================================================================================================


