ENV['BUNDLE_GEMFILE'] ||= File.expand_path('../Gemfile', __dir__)

require "bundler/setup" # Set up gems listed in the Gemfile.
require "bootsnap/setup" # Speed up boot time by caching expensive operations.
require "logger" # Rails 7.0 + concurrent-ruby >= 1.3.5 needs Logger loaded early; remove after upgrading to Rails 7.1+
