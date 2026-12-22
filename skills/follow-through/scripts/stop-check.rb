#!/usr/bin/env ruby
# frozen_string_literal: true

# Stop hook for follow-through.
#
# When the turn that's ending edited files or ran commands, block the stop once
# and ask for follow-through's report. Turns that only talked are left alone, and
# a stop that this hook already blocked (stop_hook_active) is never blocked again,
# so it can't loop. Any error exits 0 with no output: a broken hook must not trap
# a session.
#
# Written for the Ruby that ships with macOS (2.6) as well as current Ruby, so
# it avoids newer syntax.
require "json"

module StopCheck
  module_function

  # Claude Code's tool names, as they appear in transcript tool_use blocks. When
  # Claude Code renames or adds a tool that edits files or runs commands, add it
  # here. Agent (Task in older versions) is in the list because a turn that hands
  # its edits to a subagent records Agent in this transcript, not Edit.
  ACTING_TOOLS = %w[Edit Write MultiEdit NotebookEdit Bash Agent Task].freeze

  REASON = <<~TEXT.chomp
    Before ending this turn, check your reply against follow-through:
    1. What failed or isn't done (including anything stubbed or deferred)? Say it first.
    2. What's unverified, and why?
    3. What works, and which command or check showed it?
    4. Is the next action yours, with no approval needed? Then do it now instead of handing it back.
    If your reply already covers all four, end the turn without repeating it.
  TEXT

  def run
    data = JSON.parse($stdin.read)
    return if data["stop_hook_active"]

    path = data["transcript_path"]
    return if path.nil? || path.empty?
    return if (tools_used_this_turn(path) & ACTING_TOOLS).empty?

    puts JSON.generate("decision" => "block", "reason" => REASON)
  end

  # Streams the transcript rather than loading it: it can be large, and this runs
  # at the end of every turn. Each prompt starts the list over.
  def tools_used_this_turn(transcript_path)
    transcript_entries(transcript_path).each_with_object([]) do |entry, used|
      if prompt?(entry)
        used.clear
      else
        used.concat(tool_names(entry))
      end
    end
  end

  # The transcript's entries, parsed one line at a time. Lines that aren't a JSON
  # object are skipped.
  def transcript_entries(transcript_path)
    return enum_for(:transcript_entries, transcript_path) unless block_given?

    File.foreach(transcript_path, encoding: "utf-8") do |line|
      entry = begin
        JSON.parse(line)
      rescue JSON::ParserError
        nil
      end
      yield entry if entry.is_a?(Hash)
    end
  end

  # True for a user's typed prompt, false for tool results and injected meta entries.
  def prompt?(entry)
    return false if entry["type"] != "user" || entry["isMeta"]

    content = message_content(entry)
    case content
    when String then true
    when Array then content.none? { |b| b.is_a?(Hash) && b["type"] == "tool_result" }
    else false
    end
  end

  # The names of the tools an assistant entry called; empty for any other entry.
  def tool_names(entry)
    content = message_content(entry)
    return [] unless entry["type"] == "assistant" && content.is_a?(Array)

    content.select { |b| b.is_a?(Hash) && b["type"] == "tool_use" }.map { |b| b["name"] }
  end

  def message_content(entry)
    message = entry["message"]
    message.is_a?(Hash) ? message["content"] : nil
  end
end

if $PROGRAM_NAME == __FILE__
  begin
    StopCheck.run
  rescue StandardError
    nil
  end
  exit 0
end
