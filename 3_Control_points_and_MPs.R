
# ==========================================================================================================
# === 3. Control Points and MPs ============================================================================
# ==========================================================================================================

# PBS Nanaimo, 11 -12 Feb 2025
# Tom Carruthers
# tom@bluematterscience.com
# www.openMSE.com, www.bluematterscience.com, www.harveststrategies.org


# --- Notes --------------------------------------------------------------------

# This script provides greater detail on the specification of management
# procedures including size limits, effort limits, catch limits, stock
# assessments and harvest control rules.


# --- Libraries ----------------------------------------------------------------

library(openMSE)
library(Inverts)
library(Inverts.GSU)
library(Inverts.GD)
library(Inverts.MC)

# --- 3.1 --- Effort control ---------------------------------------------------

# Lets take a look at the default setting for the manila clam MP:

?MP.MC            # R package help
args(MP.MC)       # A quick commandline summary

# The argument CEff.Mult is the multiplier on current fishing effort. Lets make
# a couple of alternatives:

MP.MC.80 = MP.MC.100 = MP.MC.120 = MP.MC ###This assigns 3 new variables to the object MP.MC
formals(MP.MC.80)$CEff.Mult = 0.8 ###Formals for MP.MC.80 now set to 0.8
#Updating the default parameter for the function
formals(MP.MC.120)$CEff.Mult = 1.2 ###Formals for MP.MC.120 now set to 1.2
class(MP.MC.80) = class(MP.MC.120) = "MP" ###Makes the class for 80 and 120 = MP

# Historical reconstruction for the OM available in Inverts

objs('OM')                           # List any inverts OMs that are available
Hist.MC.E = Simulate(OM.MC.E)        # Historical reconstruction
MSE.Eff.MC.E = Project(Hist.MC.E,    # Project the three MPs
                       MPs = c("MP.MC.80","MP.MC.100","MP.MC.120"))
Splot(MSE.Eff.MC.E)                  # Plot the projection


# Q: can effort be controlled in your fisheries, in what way and how can you
#    predict the impact on fishing pressure of regulatory / management changes?



# --- 3.2 --- Investigate size limits  -----------------------------------------

# The current minimum size limit is a feature of the management procedure for
# green sea urchin:

?MP.GSU
args(MP.GSU)
formals(MP.GSU)$Min.size

# The asymptotic size in stat area 12

hist(OM.GSU.12@cpars$Linf)

# Lets examine the implications of a future size limit at 55, 60 and 65 mm

MP.GSU.55 = MP.GSU.60 = MP.GSU.65 = MP.GSU   # copy the existing MP
formals(MP.GSU.60)$Min.size = 60
formals(MP.GSU.65)$Min.size = 65
class(MP.GSU.60) = class(MP.GSU.65) = "MP"

Hist.GSU.12 = Simulate(OM.GSU.12)  # Historical reconstruction
MSE.SL.GSU.12 = Project(Hist.GSU.12, # Projection
                        c("MP.GSU.55","MP.GSU.60","MP.GSU.65"))

Splot(MSE.SL.GSU.12)


# Advanced, for the R types - get the B0 reference points directly from the
# objects

Years = OM.GSU.12@CurrentYr - OM.GSU.12@nyears+1:OM.GSU.12@proyears
Brel = MSE.SL.GSU.12@SSB / Hist.GSU.12@Ref$ReferencePoints$SSB0
Bm = apply(Brel,2:3,mean)
matplot(Years, t(Bm),
        type="l", col=c("red","green","blue"),
        lty=1, ylim=c(0,max(Bm)),ylab = "Biomass")
grid()


# Q: Why does yield not change when we increase the minimum size limit?

# Q: Why does biomass not change when we increase the minimum size limit?

# Q: Can you explain why larger minimum size is doing worse with respect to MSY
#    reference points but not B0 reference points?



# --- 3.3 --- TAC control - fixed harvest rate  --------------------------------

# Take a look at the various slots that control TACs for geoduck

?MP.GD
formals(MP.GD)$C_I.targ    # = 1, a constant rate C(current) / Index(current)
formals(MP.GD)$rotation    # 'auto', mimicks the recent pattern of closures
formals(MP.GD)$I_freq      # 'auto', uses the absolute abundance survey as index
formals(MP.GD)$HCR_CP_B    # c(0,0), no biomass control poitns, constant rate

# Specify some alternatives using the spawnMP function

C_I.targ = c(1, 5, 10)                           # Target rates rel. to current
MPs = paste0('MP.GD.CR.',C_I.targ)               # MP names
spawnMP("MP.GD", list(C_I.targ = C_I.targ), MPs) # Spawn MPs
objs('MP')                                       # Did we make them?

# Make a smaller geoduck OM, set observation error properties for index

OMs = SubCpars(OM.GD.7, 1:12)             # Just do 12 sims to speed things up
Hist.GD.7 = Simulate(OMs)                 # Hist. Reconstrn. for Stat, Area 7
Hist.GD.7 = Obs_GD(Hist.GD.7)             # Fix observation error properties

# Run projections

MSE.CR.GD.7 = Project(Hist.GD.7, MPs)     # Projection

Splot(MSE.CR.GD.7)                        # plot outcomes

DFO_tab(MSE.CR.GD.7)[1:3,]                # DFO numbers

 # Q: From these results, how much higher could the rate go before biomass could
# drop below BMSY?



# --- 3.4 --- TAC control - harvest control rules-------------------------------

# Assuming GSU in Stat Area 12 is current at twice the upper reference level and
# it is fished at half the target exploitation rate

MP.GSU.HCR = MP.GSU
formals(MP.GSU.HCR)$C_I.targ= 2       # Current rate is half rem. ref.
formals(MP.GSU.HCR)$curI_2_target = 2      # Current index is twice target
formals(MP.GSU.HCR)$HCR_CP_TAC = c(0,1)    # ranges from zero to rem. ref.
formals(MP.GSU.HCR)$HCR_CP_B = c(0.4, 0.8) # LRP CP is half USR CP
class(MP.GSU.HCR) = "MP"

MSE.HCR.GSU.12 = Project(Hist.GSU.12, c("MP.GSU.HCR","MP.GSU"))

Splot(MSE.HCR.GSU.12)

# Q: Are empirical HCRs a possibility in your fisheries?

# Q: As things stand, would a hockey stick similar to that proposed in the
# precautionary approach make any different to management advice?



# --- 3.5 --- Data rich assessment MPs -----------------------------------------

# A number of data rich management procedures are available to you as part of
# the openMSE package. These allow you to investigate the possible benefits of
# model - based management approaches.

avail('MP')

# Some of these are combinations of assessment model and harvest control rule:

# SP: state-space surplus production model
# SCA: statistical catch at age
# DDSS: state-space delay differential model

# MSY: fishing at FMSY x VBMSY
# 75MSY: fishing at 0.75 x FMSY x VBMSY
# 40:10: with a 40-10 harvest control rule (zero fishing below 10% B0)

# We can test some for GSU in Stat. area 12:

MSE.DRA.GSU.12 = Project(Hist.GSU.12, c("SP_MSY", "SCA_MSY","DDSS_MSY"))

Splot(MSE.DRA.GSU.12)

# These data rich assessments are a combination of an assessment of class
# 'Assess' and a harvest control rule of class 'HCR'.

avail('Assess')
avail('HCR')

# You can glue these together to make your own assessment - HCR combinations:

?make_MP

myMP_HCR = make_MP(SCA,
                   HCR_segment, # has arguments (below) for the control points
                   OCP_type = "SSB_SSBMSY", # ind. var. (x axis) is SSB / SSBMSY
                   Ftarget_type = "FMSY", # dep. var. (y axis) is F / FMSY
                   OCP = c(0.1,0.4),      # lower/upper control points (x axis)
                   relF = c(0,1))         # lower/upper control poitns (y axis)


# Q: If fishing at FMSY according to these assessments does not lead to FMSY
# fishing and BMSY outcomes, then what does this tell us about control points
# and refernece points?



# --- 3.6 --- Short-cut MPs ----------------------------------------------------

# The model-based MPs took a long time to run. What if we emulate their
# statistical properties - ie we take the true known control points from the OM
# and add some typical estimation error to those?

my_SC = make_MP(Shortcut,

                HCR_segment, # HCR segment has arguments (below) for the control points
                OCP_type = "SSB_SSBMSY", # ind. var. (x axis) is SSB / SSBMSY
                Ftarget_type = "FMSY", # dep. var. (y axis) is F / FMSY
                OCP = c(0.1,0.4),      # lower/upper control points (x axis)
                relF = c(0,1),         # lower/upper control points (y axis)

                method = "B",  # Shortcut emulates biomass estimation
                B_err = c(0.2, # 10% coefficient of variation (precision)
                          0.4, # 20% lag-1 autocorrelation in error
                          1))  # Unbiased on average (1.1 would be 10% positively biased)

myMSE = Project(Hist.GSU.12 ,c("myMP_HCR", "my_SC"))



# --- 3.7 --- Advanced ---------------------------------------------------------

# Q: What is the highest long term yield (LTY) you can obtain for OM.MC.E with
# less than a 5% chance of entering the critical zone in the long term (P_Cr_L)?
# tip: these metrics are produced by the DFO_tab function.



# === END =================================================================================================


