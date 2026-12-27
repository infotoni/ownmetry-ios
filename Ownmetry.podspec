Pod::Spec.new do |s|
  s.name             = 'Ownmetry'
  s.version          = '0.1.0'
  s.summary          = 'Analítica autoalojada para apps iOS (ownmetry.com)'
  s.description      = 'SDK nativo para enviar eventos a una instalación de Ownmetry desde apps iOS. Sin dependencias externas.'
  s.homepage         = 'https://ownmetry.com'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Ownmetry' => 'https://ownmetry.com' }
  s.source           = { :git => 'https://github.com/infotoni/ownmetry-ios.git', :tag => s.version.to_s }
  s.ios.deployment_target = '13.0'
  s.source_files     = 'Sources/Ownmetry/**/*.swift'
  s.swift_version    = '5.9'
end
