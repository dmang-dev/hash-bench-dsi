#---------------------------------------------------------------------------------
# devkitPro DSi Makefile for hash-bench-dsi.
#
# Identical to the hash-bench-nds Makefile except:
#   - LDFLAGS uses `dsi_arm9.specs` (not ds_arm9.specs)
#   - Target binary is `hash-bench-dsi.nds`
#   - At runtime, main.c calls setCpuClock(true) to bump ARM9 to 134 MHz
#
# Compatible with: DSi, DSi XL, 2DS, 3DS / 3DS XL, New 3DS / New 3DS XL
# (loaded via Unlaunch / TWiLight Menu / homebrew launcher).
# NOT compatible with original DS / DS Lite — DSi-mode ROM, requires TWL.
#---------------------------------------------------------------------------------
.SUFFIXES:
#---------------------------------------------------------------------------------

ifeq ($(strip $(DEVKITARM)),)
$(error "Please set DEVKITARM in your environment. export DEVKITARM=<path to>devkitARM")
endif

GAME_TITLE     := hash-bench-dsi
GAME_SUBTITLE1 := 32 hash algos @ 134 MHz
GAME_SUBTITLE2 := built with devkitARM

include $(DEVKITARM)/ds_rules

#---------------------------------------------------------------------------------
TARGET   := hash-bench-dsi
BUILD    := build
SOURCES  := source
INCLUDES := include
DATA     :=
GRAPHICS :=

#---------------------------------------------------------------------------------
ARCH     := -march=armv5te -mtune=arm946e-s

CFLAGS   := -g -Wall -O2 -ffunction-sections -fdata-sections \
            $(ARCH) $(INCLUDE) -DARM9 -DHBENCH_DSI_MODE
CXXFLAGS := $(CFLAGS) -fno-rtti -fno-exceptions
ASFLAGS  := -g $(ARCH)
# Use the standard ds_arm9.specs — ds_rules.mk substitutes it for the
# calico ds9.specs at link time (which provides __libnds_mpu_setup
# and friends). The "DSi-enhanced" behaviour is runtime, not link-time:
# main.c calls setCpuClock(true) to bump ARM9 from 67 → 134 MHz on
# devices that report isDSiMode() == true (DSi / DSi XL / 2DS / 3DS /
# New 3DS family, when loaded via TWiLight / Unlaunch).
LDFLAGS   = -specs=ds_arm9.specs -g $(ARCH) -Wl,-Map,$(notdir $*.map)

LIBS     := -lnds9
LIBDIRS  := $(LIBNDS) $(PORTLIBS)

#---------------------------------------------------------------------------------
ifneq ($(BUILD),$(notdir $(CURDIR)))
#---------------------------------------------------------------------------------

export OUTPUT := $(CURDIR)/$(TARGET)

export VPATH := $(foreach dir,$(SOURCES),$(CURDIR)/$(dir)) \
                $(foreach dir,$(DATA),$(CURDIR)/$(dir))

export DEPSDIR := $(CURDIR)/$(BUILD)

CFILES   := $(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.c)))
CPPFILES := $(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.cpp)))
SFILES   := $(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.s)))
BINFILES := $(foreach dir,$(DATA),$(notdir $(wildcard $(dir)/*.*)))

ifeq ($(strip $(CPPFILES)),)
    export LD := $(CC)
else
    export LD := $(CXX)
endif

export OFILES_BIN     := $(addsuffix .o,$(BINFILES))
export OFILES_SOURCES := $(CPPFILES:.cpp=.o) $(CFILES:.c=.o) $(SFILES:.s=.o)
export OFILES         := $(OFILES_BIN) $(OFILES_SOURCES)

export HFILES := $(addsuffix .h,$(subst .,_,$(BINFILES)))

export INCLUDE := $(foreach dir,$(INCLUDES),-iquote $(CURDIR)/$(dir)) \
                  $(foreach dir,$(LIBDIRS),-I$(dir)/include) \
                  -I$(CURDIR)/$(BUILD)

export LIBPATHS := $(foreach dir,$(LIBDIRS),-L$(dir)/lib)

.PHONY: $(BUILD) clean

$(BUILD):
	@[ -d $@ ] || mkdir -p $@
	@$(MAKE) --no-print-directory -C $(BUILD) -f $(CURDIR)/Makefile

clean:
	@echo clean ...
	@rm -fr $(BUILD) $(TARGET).elf $(TARGET).nds

#---------------------------------------------------------------------------------
else
#---------------------------------------------------------------------------------

DEPENDS := $(OFILES:.o=.d)

$(OUTPUT).nds : $(OUTPUT).elf
$(OUTPUT).elf : $(OFILES)

-include $(DEPENDS)

#---------------------------------------------------------------------------------
endif
#---------------------------------------------------------------------------------
