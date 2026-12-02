module Suse
  # Lives in its own file so that Zeitwerk can autoload it by name (Suse::ValidationError), independently
  # of whether Suse::Validator has already been loaded.
  class ValidationError < APIError
    setup 'validation_failed'
  end
end
