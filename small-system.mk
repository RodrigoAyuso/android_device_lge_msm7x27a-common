# Copyright (C) 2026 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Included by BoardConfigCommon.mk, after product_config.mk has set these variables
# and before any package uses them. Products can only add languages to the ones they
# inherit (languages_full.mk), so the choice has to be made here.
#
# DEXPREOPT is not touched: without it the first boot takes half an hour.

# Languages of the resources. Each one costs about 1.4 MB, and every app reads the
# headers of all of them when it starts. en_XA and ar_XB, for tests, go away too.
# Set LGE_ALL_LOCALES := true to keep the full list, or CUSTOM_LOCALES to add some.
LGE_LOCALES := \
    en_US en_GB en_IN \
    pt_BR pt_PT es_ES es_US \
    fr_FR de_DE it_IT nl_NL \
    pl_PL cs_CZ ro_RO hu_HU el_GR tr_TR \
    ru_RU uk_UA \
    ar_EG fa_IR hi_IN in_ID vi_VN

ifneq ($(LGE_ALL_LOCALES),true)
lge_dropped_locales := $(filter-out $(LGE_LOCALES) $(CUSTOM_LOCALES),$(PRODUCT_LOCALES))
PRODUCT_LOCALES := $(filter-out $(lge_dropped_locales),$(PRODUCT_LOCALES))
PRODUCT_AAPT_CONFIG_SP := $(filter-out $(lge_dropped_locales),$(PRODUCT_AAPT_CONFIG_SP))
PRODUCT_AAPT_CONFIG := $(subst $(space),$(comma),$(strip $(PRODUCT_AAPT_CONFIG_SP)))
PRODUCT_AAPT_FLAGS := $(filter-out --pseudo-localize,$(PRODUCT_AAPT_FLAGS))
PRODUCT_AAPT2_CFLAGS := $(filter-out --pseudo-localize,$(PRODUCT_AAPT2_CFLAGS))
lge_dropped_locales :=

# Dictionaries of the keyboard. LatinIME has de, en, es, fr, it, pt_BR and ru of its
# own. From the ones that LineageOS adds keep cs, el, hu, nl, pl and pt_PT; the
# Ukrainian one alone takes 10.7 MB. Typing works in the other languages, but
# without suggestions.
PRODUCT_PACKAGE_OVERLAYS := \
    $(patsubst vendor/cm/overlay/dictionaries,device/lge/msm7x27a-common/overlay-dictionaries,$(PRODUCT_PACKAGE_OVERLAYS))
endif

# crDroid copies the keyboard library of Google, for typing with gestures. It divides with
# sdiv, which the Cortex-A5 does not have, and LatinIME crashed as soon as it opened a
# dictionary. Without that file it uses its own library.
PRODUCT_COPY_FILES := $(filter-out %:system/lib/libjni_latinimegoogle.so,$(PRODUCT_COPY_FILES))

# A script that starts nine processes to draw a logo in the log.
PRODUCT_COPY_FILES := $(filter-out %:system/etc/init.d/00banner,$(PRODUCT_COPY_FILES))
