SHELL := /bin/bash
.PHONY: help status all claude codex gemini clean clean-claude clean-codex clean-gemini

SRC_DIR := $(CURDIR)/instructions/software
SCRIPTS := $(CURDIR)/scripts

CLAUDE_HOME := $(HOME)/.claude
CODEX_HOME  := $(HOME)/.codex
GEMINI_HOME := $(HOME)/.gemini

BLOCK_MARKER := <!-- BEGIN regyrock/agentic-workflows managed block -->

help: ## show this help
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | sed 's/:.*## /\t/'

status: ## show what's configured
	@BEGIN_MARKER='$(BLOCK_MARKER)'; \
	END_MARKER='<!-- END regyrock/agentic-workflows managed block -->'; \
	extract_block='BEGIN { found=0 } $$0 == b { found=1 } found { print } $$0 == e { found=0 }'; \
	for tuple in "claude:$(CLAUDE_HOME):CLAUDE.md" "codex:$(CODEX_HOME):AGENTS.md" "gemini:$(GEMINI_HOME):GEMINI.md"; do \
	  name=$${tuple%%:*}; rest=$${tuple#*:}; home=$${rest%%:*}; file=$${rest#*:}; \
	  path="$$home/$$file"; \
	  if [ -f "$$path" ] && grep -qF "$$BEGIN_MARKER" "$$path"; then \
	    tmpfile=$$(mktemp); \
	    bash $(SCRIPTS)/generate-$${name}.sh $(SRC_DIR) "$$tmpfile" >/dev/null 2>&1; \
	    hash_cmd=$$(command -v md5sum >/dev/null 2>&1 && echo "md5sum" || echo "md5"); \
	    installed=$$(awk -v b="$$BEGIN_MARKER" -v e="$$END_MARKER" "$$extract_block" "$$path" | $$hash_cmd); \
	    expected=$$(awk -v b="$$BEGIN_MARKER" -v e="$$END_MARKER" "$$extract_block" "$$tmpfile" | $$hash_cmd); \
	    rm -f "$$tmpfile"; \
	    if [ "$$installed" = "$$expected" ]; then \
	      echo "$$name: configured $$path"; \
	    else \
	      echo "$$name: stale $$path — run: make $$name"; \
	    fi; \
	  elif [ -f "$$path" ]; then \
	    echo "$$name: not configured — run: make $$name"; \
	  elif [ -d "$$home" ]; then \
	    echo "$$name: not configured — run: make $$name"; \
	  else \
	    echo "$$name: not installed"; \
	  fi; \
	done

all: claude codex gemini ## install regyrock/agentic-workflows into all agents

claude: ## install regyrock/agentic-workflows into ~/.claude/CLAUDE.md
	@mkdir -p $(CLAUDE_HOME)
	@$(SCRIPTS)/generate-claude.sh $(SRC_DIR) $(CLAUDE_HOME)/CLAUDE.md

codex: ## install regyrock/agentic-workflows into ~/.codex/AGENTS.md
	@mkdir -p $(CODEX_HOME)
	@$(SCRIPTS)/generate-codex.sh $(SRC_DIR) $(CODEX_HOME)/AGENTS.md

gemini: ## install regyrock/agentic-workflows into ~/.gemini/GEMINI.md
	@mkdir -p $(GEMINI_HOME)
	@$(SCRIPTS)/generate-gemini.sh $(SRC_DIR) $(GEMINI_HOME)/GEMINI.md

clean: clean-claude clean-codex clean-gemini ## uninstall regyrock/agentic-workflows from all agents

clean-claude: ## uninstall regyrock/agentic-workflows from ~/.claude/CLAUDE.md
	@$(SCRIPTS)/remove-block.sh $(CLAUDE_HOME)/CLAUDE.md

clean-codex: ## uninstall regyrock/agentic-workflows from ~/.codex/AGENTS.md
	@$(SCRIPTS)/remove-block.sh $(CODEX_HOME)/AGENTS.md

clean-gemini: ## uninstall regyrock/agentic-workflows from ~/.gemini/GEMINI.md
	@$(SCRIPTS)/remove-block.sh $(GEMINI_HOME)/GEMINI.md
