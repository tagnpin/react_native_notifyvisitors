require 'json'
package_json = JSON.parse(File.read('package.json'))

Pod::Spec.new do |s|
  s.name              = "react-native-notifyvisitors"
  s.version           = package_json["version"]
  s.summary           = package_json["description"]
  s.homepage          = "https://github.com/tagnpin/react-native-notifyvisitors"
  s.license           = package_json["license"]
  s.author            = { package_json["author"] => package_json["author"] }
  s.platform          = :ios
  s.ios.deployment_target = '13.0'
  s.source            = { :git => "#{package_json["repository"]["url"]}.git", :tag => "#{s.version}" }
  s.source_files      = ['ios/RNNotifyvisitors/*.{h,m}']
  s.static_framework  = true  
  # The "React" pod is required due to the use of RCTBridgeModule, RCTEventEmitter, etc
  # Ensuring we have version 0.13.0 or greater to avoid a cocoapods issue noted in React Native's release notes
  #   https://github.com/facebook/react-native/releases/tag/v0.13.0
  #   The last stable version on Cocapod's repo is 0.11.0 as we want to ignore it to always use the local copy.
  s.dependency 'React',  '>= 0.13.0', '< 1.0.0'

  # REQUIRED: Ensure you have the following in your project's Podfile
  # pod 'React', :path => '../node_modules/react-native/'

  # Keep existing installs on CocoaPods unless the host Podfile opts in.
  if ENV['NOTIFYVISITORS_USE_SPM'] == '1' || (defined?($RNNotifyVisitorsUseSPM) && $RNNotifyVisitorsUseSPM == true)
    require_relative 'scripts/rn_notifyvisitors_spm'

    # Only the host app links the SwiftPM products. Registering them again
    # on the pod can produce duplicate XCFramework signatures during archive.
    # Compile the static bridge against the matching 1.0.9 headers shipped here.
    frameworks = %w[notifyvisitors notifyvisitorsNudges]
    s.preserve_paths = frameworks.map { |name| "ios/#{name}.xcframework/**/Headers/*.h" }
    s.pod_target_xcconfig = {
      'NV_SDK_SLICE' => 'ios-arm64',
      'NV_SDK_SLICE[sdk=iphonesimulator*]' => 'ios-arm64_x86_64-simulator',
      'NV_SDK_SLICE[sdk=macosx*]' => 'ios-arm64_x86_64-maccatalyst',
      'NV_SDK_HEADERS' => 'Headers',
      'NV_SDK_HEADERS[sdk=macosx*]' => 'Versions/A/Headers',
      'HEADER_SEARCH_PATHS' => frameworks.map { |name|
        %Q("$(PODS_TARGET_SRCROOT)/ios/#{name}.xcframework/$(NV_SDK_SLICE)/#{name}.framework/$(NV_SDK_HEADERS)")
      }.join(' ')
    }
  else
    s.dependency 'notifyvisitors', '9.0.3'
    s.dependency 'notifyvisitorsNudges', '0.0.3'
  end

end
