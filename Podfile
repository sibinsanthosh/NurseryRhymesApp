platform :ios, '15.0'

target 'NurseryRhymes For Chilldren' do
  use_frameworks!

  # Pods for NurseryRhymes For Chilldren
  pod 'Google-Mobile-Ads-SDK'

end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
    end
  end
end
