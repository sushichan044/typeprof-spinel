# frozen_string_literal: true

require_relative "lib/ore/cli"

module LibIO
  ffi_func :isatty, [:int], :int
end

# Copy ARGV into a regular String array so the CLI can store it in an
# instance variable without spinel propagating the special argv type.
args = []
i = 0
while i < ARGV.length
  args.push(ARGV[i])
  i += 1
end

exit Ore::CLI.new(argv: args, stdin_is_tty: LibIO.isatty(0) == 1).run
