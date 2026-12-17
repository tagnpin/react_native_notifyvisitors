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
    unless respond_to?(:spm_dependency, true)
      raise Pod::Informative, 'NotifyVisitors requires React Native’s spm_dependency helper. Load react_native_pods.rb or unset the SwiftPM opt-in to use CocoaPods.'
    end

    # Share the app's device build directory so Xcode stages each SwiftPM
    # XCFramework signature only once when archiving the bridge and app.
    s.pod_target_xcconfig = {
      'CONFIGURATION_BUILD_DIR[sdk=iphoneos*]' => '$(PODS_CONFIGURATION_BUILD_DIR)'
    }

    spm_dependency(s,
      url: 'https://github.com/tagnpin/nvecta-ios-sdk.git',
      requirement: { kind: 'exactVersion', version: '1.0.9' },
      products: ['notifyvisitors', 'notifyvisitorsNudges']
    )
  else
    s.dependency 'notifyvisitors', '9.0.3'
    s.dependency 'notifyvisitorsNudges', '0.0.3'
  end

end
