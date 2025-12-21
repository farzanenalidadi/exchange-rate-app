# frozen_string_literal: true

class Caching::Policy

  def expires_in
    raise NotImplementedError, "not implemented"
  end

  def cache_key
    raise NotImplementedError, "not implemented"
  end

  def cacheable?
    raise NotImplementedError, "not implemented"
  end
end
