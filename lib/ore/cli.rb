# frozen_string_literal: true

require_relative "factorizer"

module Ore
  class CLI
    VERSION = "0.1.0"

    def initialize(argv:, stdin_is_tty:)
      @argv = argv
      @stdin_is_tty = stdin_is_tty
    end

    def run
      args = parse_options(@argv)
      return factor_all(args) unless args.empty?

      if @stdin_is_tty
        $stderr.puts(usage)
        return 1
      end

      factor_all(read_stdin)
    end

    private

    #: (Array[String]) -> Array[String]
    def parse_options(argv)
      rest = []
      i = 0
      while i < argv.length
        arg = argv[i]
        if arg == "-h" || arg == "--help"
          puts(usage)
          exit(0)
        elsif arg == "-v" || arg == "--version"
          puts("ore #{VERSION}")
          exit(0)
        elsif arg.start_with?("-") && arg != "-"
          $stderr.puts("ore: invalid option: #{arg}")
          $stderr.puts(usage)
          exit(1)
        else
          rest.push(arg)
        end

        i += 1
      end

      rest
    end

    #: () -> Array[String]
    def read_stdin
      lines = []
      while (line = gets)
        token = line&.strip
        lines.push(token) unless token.nil? || token.empty?
      end

      lines
    end

    #: (Array[String]) -> Integer
    def factor_all(tokens)
      status = 0
      tokens.each do |token|
        unless valid_positive_integer?(token)
          $stderr.puts("ore: '#{token}' is not a valid positive integer")
          status = 1
          next
        end

        n = token.to_i
        factors = Factorizer.new(n).factors
        puts("#{n} = #{format_factors(factors)}")
      end

      status
    end

    #: (Array[Integer]) -> String
    def format_factors(factors)
      return "1" if factors.empty?

      parts = []
      prev = factors[0]
      count = 1
      i = 1
      while i < factors.length
        p = factors[i]
        if p == prev
          count += 1
        else
          parts.push(count == 1 ? prev.to_s : "#{prev}^#{count}")
          prev = p
          count = 1
        end

        i += 1
      end

      parts.push(count == 1 ? prev.to_s : "#{prev}^#{count}")

      parts.join(" * ")
    end

    #: (String) -> bool
    def valid_positive_integer?(token)
      return false unless token.match?(/\A\d+\z/)

      token.to_i >= 1
    end

    #: () -> String
    def usage
      "Usage: ore [options] [NUMBER...]\n" \
        "    -h, --help       Show this help\n" \
        "    -v, --version    Show version"
    end
  end
end
