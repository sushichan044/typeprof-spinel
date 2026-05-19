# frozen_string_literal: true

require "optparse"

require_relative "factorizer"

module Ore
  class CLI
    VERSION = "0.1.0"

    def initialize(argv:, stdin: $stdin, stdout: $stdout, stderr: $stderr)
      @argv = argv
      @stdin = stdin
      @stdout = stdout
      @stderr = stderr
    end

    def run
      args = parse_options(@argv)
      return 1 if args.nil?

      inputs = args.empty? ? read_stdin : args
      factor_all(inputs)
    rescue SystemExit => e
      e.status
    end

    private

    #: (Array[String]) -> Array[String] | nil
    def parse_options(argv)
      parser = OptionParser.new do |o|
        o.banner = "Usage: ore [options] [NUMBER...]"
        o.on("-h", "--help", "Show this help") do
          @stdout.puts(o)
          exit(0)
        end

        o.on("-v", "--version", "Show version") do
          @stdout.puts("ore #{VERSION}")
          exit(0)
        end
      end

      parser.parse(argv)
    rescue OptionParser::ParseError => e
      @stderr.puts("ore: #{e.message}")
      @stderr.puts(parser)
      []
    end

    #: () -> Array[String]
    def read_stdin
      lines = []
      @stdin.each_line do |line|
        token = line.strip
        lines << token unless token.empty?
      end

      lines
    end

    def factor_all(tokens)
      status = 0
      tokens.each do |token|
        n = parse_integer(token)
        if n.nil?
          @stderr.puts("ore: '#{token}' is not a valid positive integer")
          status = 1
          next
        end

        factors = Factorizer.new(n).factors
        @stdout.puts("#{n} = #{format_factors(factors)}")
      end

      status
    end

    def format_factors(factors)
      return "1" if factors.empty?

      counts = factors.tally
      parts = counts.map { |prime, exp| exp == 1 ? prime.to_s : "#{prime}^#{exp}" }
      parts.join(" * ")
    end

    def parse_integer(token)
      return nil unless token.match?(/\A\d+\z/)

      n = Integer(token, 10)
      return nil if n.nil?

      n >= 1 ? n : nil
    end
  end
end
