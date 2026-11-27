#######################
# ClaudeCode commands #
#######################

claude-image      = claude-code
claude-claude-dir = $(PWD)/_docker/claude/data/.claude

# Build Claude Code Docker image.
#
# Usage:
#   make claude.build [no-cache=(no|yes)]

claude.build:
	docker build --force-rm \
		$(if $(call eq,$(no-cache),yes),--no-cache,) \
		-t $(claude-image) \
		$(PWD)/_docker/claude/

# Run Claude Code interactively inside Docker.
#
# Usage:
#   make claude.run [cmd=(<empty>|<claude-args>)]
#                   [env-file=(my.env|<path>)]

claude.run:
	@mkdir -p $(claude-claude-dir)
	docker run --rm -it \
		-v $(PWD):/work \
		-w /work \
		-v $(claude-claude-dir):/home/claude \
		--user $(shell id -u):$(shell id -g) \
		-e HOME=/home/claude \
		$(claude-image) \
		claude /remote-control $(cmd)




##################
# .PHONY section #
##################

.PHONY: claude.build claude.run
