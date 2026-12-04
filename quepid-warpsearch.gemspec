# frozen_string_literal: true

Gem::Specification.new do |s|
  s.name     = 'quepid-warpsearch'
  s.version  = '0.1.0'
  s.summary  = 'WarpSearch search engine preset for Quepid'
  s.authors  = [ 'Quepid contributors' ]
  s.license  = 'Apache-2.0'
  s.homepage = 'https://github.com/frutik/QuepidWarp'
  s.files    = Dir['lib/**/*', 'app/**/*', 'mappers/**/*', 'public/**/*', 'README.md']
  s.required_ruby_version = '>= 4.0'
  s.metadata['rubygems_mfa_required'] = 'true'
end
