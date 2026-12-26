# SPDX-License-Identifier: GPL-2.0-only
#
# Build identity, upstream kernel version/type and the hook mode banner.
# Included from kernel/Kbuild after MDIR is resolved.

REPO_OWNER  := shirkneko
REPO_NAME   := SukiSU
REPO_BRANCH := main

VERSION_BASE   := 30000
VERSION_OFFSET := 996

GIT_BIN  := /usr/bin/env PATH="$$PATH":/usr/bin:/usr/local/bin git

VENDOR_VERSION_MK := $(dir $(lastword $(MAKEFILE_LIST)))vendor-version.mk
include $(VENDOR_VERSION_MK)

KSU_SRC := $(if $(filter $(srctree),$(src)),$(src),$(srctree)/$(src))
KSU_SRC := $(if $(wildcard $(KSU_SRC)/../.git),$(KSU_SRC),$(MDIR))

git_short_sha    = $(shell cd $(KSU_SRC) && $(GIT_BIN) rev-parse --short=8 HEAD 2>/dev/null)
# CI checks out a detached commit, where `rev-parse --abbrev-ref HEAD` reports
# the literal "HEAD". Fall back to the ref the runner was triggered for, then to
# any local/remote-tracking branch pointing at the checked-out commit.
git_branch       = $(if $(strip $(KSU_BUILD_REF)),$(KSU_BUILD_REF),$(shell cd $(KSU_SRC) && b=$$($(GIT_BIN) rev-parse --abbrev-ref HEAD 2>/dev/null) || b=; if [ -z "$$b" ] || [ "$$b" = HEAD ]; then b=$${GITHUB_HEAD_REF:-$${GITHUB_REF_NAME:-$${CI_COMMIT_REF_NAME:-$${BRANCH_NAME:-}}}}; fi; if [ -z "$$b" ] || [ "$$b" = HEAD ]; then b=$$($(GIT_BIN) for-each-ref --points-at HEAD --format='%(refname:short)' refs/heads refs/remotes/origin 2>/dev/null | sed 's|^origin/||' | grep -v '^HEAD$$' | head -n1); fi; printf '%s' "$${b:-unknown}"))
git_commit_count = $(shell cd $(KSU_SRC) && { $(GIT_BIN) rev-list --count $(REPO_BRANCH) 2>/dev/null || $(GIT_BIN) rev-list --count origin/$(REPO_BRANCH) 2>/dev/null; })
git_latest_tag   = $(shell cd $(KSU_SRC) && $(GIT_BIN) describe --tags --abbrev=0 --match 'v[0-9]*' 2>/dev/null | sed 's/^v//')

KSU_SHA         := $(or $(KSU_VENDOR_COMMIT),$(call git_short_sha))
KSU_BRANCH      := $(or $(KSU_VENDOR_BRANCH),$(call git_branch))
LOCAL_COUNT     := $(or $(KSU_VENDOR_MAIN_COUNT),$(call git_commit_count))
KSU_VERSION     := $(if $(LOCAL_COUNT),$(shell expr $(VERSION_BASE) + $(LOCAL_COUNT) + $(VERSION_OFFSET)),$(VERSION_BASE))
VERSION_TAG     := $(or $(KSU_VENDOR_TAG),$(call git_latest_tag),3.0.0)
KSU_VERSION_FULL := $(if $(KSU_SHA),v$(VERSION_TAG)-$(KSU_SHA)@$(KSU_BRANCH),v$(VERSION_TAG)-$(REPO_NAME)-unknown@unknown)
$(info -- $(REPO_NAME) version: $(KSU_VERSION) [$(KSU_VERSION_FULL)])

CFLAGS_core/init.o += -DKSU_VERSION=$(KSU_VERSION)
CFLAGS_core/init.o += -DKSU_VERSION_FULL=\"$(KSU_VERSION_FULL)\"

KERNEL_VERSION := $(VERSION).$(PATCHLEVEL)
KERNEL_TYPE := Non-GKI
# Check for GKI 2.0 (5.10+ or 6.x+)
ifneq ($(shell test \( $(VERSION) -ge 5 -a $(PATCHLEVEL) -ge 10 \) -o $(VERSION) -ge 6; echo $$?),0)
# Check for GKI 1.0 (5.4)
ifeq ($(shell test $(VERSION)-$(PATCHLEVEL) = 5-4; echo $$?),0)
KERNEL_TYPE := GKI 1.0
endif
else
KERNEL_TYPE := GKI 2.0
endif
$(info -- KERNEL_VERSION: $(KERNEL_VERSION))
$(info -- KERNEL_TYPE: $(KERNEL_TYPE))

ifeq ($(CONFIG_KSU_SUSFS), y)
$(info -- $(REPO_NAME): using SUSFS_INLINE_HOOK)
else ifeq ($(CONFIG_KSU_HACK_ARM64_BRANCH_LINK), y)
$(info -- $(REPO_NAME): using ARM64_BRANCH_LINK)
else ifeq ($(CONFIG_KSU_TAMPER_SYSCALL_TABLE), y)
$(info -- $(REPO_NAME): using TAMPER_SYSCALL_TABLE)
else ifeq ($(CONFIG_KSU_KPROBES_KSUD), y)
$(info -- $(REPO_NAME): using KPROBES_KSUD)
else
$(info -- $(REPO_NAME): using Unknown)
endif
