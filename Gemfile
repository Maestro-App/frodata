# frozen_string_literal: true

source "https://rubygems.org"

# Specify your gem's dependencies in frodata.gemspec
gemspec

# CI pins faraday to each end of the gemspec range (see .github/workflows/test.yml).
gem "faraday", ENV["FARADAY_VERSION"] unless ENV["FARADAY_VERSION"].to_s.empty?
