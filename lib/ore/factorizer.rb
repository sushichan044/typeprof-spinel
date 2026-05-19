# frozen_string_literal: true

module Ore
  class Factorizer
    def initialize(n)
      @n = n
    end

    #: () -> Array[Integer]
    def factors
      raise ArgumentError, "n must be >= 1" if @n < 1

      result = []
      remaining = @n
      divisor = 2
      while divisor * divisor <= remaining
        while (remaining % divisor).zero?
          result << divisor
          remaining /= divisor
        end

        divisor += 1
      end

      result << remaining if remaining > 1
      result
    end
  end
end
