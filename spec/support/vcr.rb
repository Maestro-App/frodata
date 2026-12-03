require 'vcr'

VCR.configure do |c|
  c.cassette_library_dir = 'spec/fixtures/vcr_cassettes'
  c.hook_into :faraday
  # CI never records: an unmatched request fails instead of reaching the live demo service.
  c.default_cassette_options = { record: ENV['CI'] ? :none : :new_episodes }
  c.debug_logger = File.open(ENV['VCR_LOG'], 'w') if ENV['VCR_LOG']
  c.configure_rspec_metadata!
end
