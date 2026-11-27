#!/bin/sh
# Format claude --output-format stream-json output for CI logs.
# Usage: claude ... | sh .claude/fmt-claude-stream.sh
jq -r --unbuffered '
  def reset:  "[0m";
  def bold:   "[1m";
  def dim:    "[2m";
  def green:  "[32m";
  def red:    "[31m";
  def yellow: "[33m";
  def cyan:   "[36m";

  def tool_line:
    .name as $n | .input as $i |
    if   $n == "Bash"  then "\($n)(\($i.description // ""))\n\(dim)  $ \(($i.command // "") | split("\n")[0] | .[0:120])\(reset)"
    elif $n == "Read"  then "\($n)(\($i.file_path // "")\(if $i.offset then ":\($i.offset)" else "" end))"
    elif $n == "Edit"  then "\($n)(\($i.file_path // ""))"
    elif $n == "Write" then "\($n)(\($i.file_path // ""))"
    elif $n == "Agent" then "\($n)(\($i.description // ""))"
    elif $n == "Grep"  then "\($n)(\($i.pattern // "") in \($i.path // "."))"
    else "\($n)(\($i | keys | join(", ")))"
    end;

  def content_text:
    .content | if type == "string" then . else (.[0].text? // "") end;

  def ok_preview(lines):
    content_text | split("\n") | .[0:lines] | to_entries
    | map(if .key == 0 then "\(green)  ✓\(reset)  \(dim)\(.value)\(reset)"
                       else "\(dim)     \(.value)\(reset)" end)
    | join("\n");

  def err_preview(lines):
    content_text | split("\n") | .[0:lines] | to_entries
    | map(if .key == 0 then "\(red)  ✗  \(.value)\(reset)"
                       else "\(red)     \(.value)\(reset)" end)
    | join("\n");

  if .type == "system" then
    "\(cyan)\(bold)=== \(.model // "claude") | session \(.session_id[0:8] // "?") ===\(reset)\n"
  elif .type == "assistant" then
    ([ (.message.content // [])[] |
      if .type == "text" then
        (.text | gsub("\\n+$"; "") | split("\n") | map("\(dim)│\(reset) \(.)") | join("\n"))
      elif .type == "tool_use" then "\n\(yellow)⏺ \(tool_line)\(reset)"
      else empty end
    ] | join("") | select(. != ""))
  elif .type == "user" then
    ([ (.message.content // [])[] |
      if .type == "tool_result" then
        if .is_error // false then err_preview(8) else ok_preview(3) end
      else empty end
    ] | join("") | select(. != ""))
  elif .type == "result" then
    if .is_error // false then
      "\n\(red)\(bold)=== FAILED: \(.num_turns) turns | $\(.total_cost_usd // 0) ===\(reset)"
    else
      "\n\(green)\(bold)=== SUCCESS: \(.num_turns) turns | $\(.total_cost_usd // 0) ===\(reset)"
    end
  else empty
  end
' 2>/dev/null || true
