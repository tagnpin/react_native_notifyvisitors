require 'cocoapods'
require 'minitest/autorun'
require 'tmpdir'
require_relative '../scripts/rn_notifyvisitors_spm'

class RNNotifyVisitorsSPMTest < Minitest::Test
  Aggregate = Struct.new(:name, :platform, :specs, :user_targets)
  Installer = Struct.new(:aggregate_targets)

  def setup
    @previous = ENV['NOTIFYVISITORS_USE_SPM']
    ENV['NOTIFYVISITORS_USE_SPM'] = '1'
    @dir = Dir.mktmpdir
    @project = Xcodeproj::Project.new(File.join(@dir, 'Host.xcodeproj'))
    @app = @project.new_target(:application, 'Host', :ios, '15.1')
    spec = Pod::Specification.new { |s| s.name = 'react-native-notifyvisitors' }
    @aggregate = Aggregate.new('Host', Pod::Platform.new(:ios), [spec], [@app])
    @installer = Installer.new([@aggregate])
    @podfile = Pod::Podfile.new
  end

  def teardown
    ENV['NOTIFYVISITORS_USE_SPM'] = @previous
    FileUtils.remove_entry(@dir)
  end

  def install
    @podfile.post_integrate!(@installer)
  end

  def test_scopes_apps_and_preserves_callback_across_installs
    @aggregate.user_targets << @project.new_target(:application, 'Second', :ios, '15.1')
    @aggregate.user_targets << @project.new_target(:app_extension, 'Service', :ios, '15.1')
    unrelated = @project.new_target(:application, 'Other', :ios, '15.1')
    @installer.aggregate_targets << Aggregate.new('Other', @aggregate.platform, [], [unrelated])
    calls = []
    @podfile.post_integrate { |installer| calls << installer }
    install
    first = File.read(@project.path + 'project.pbxproj')
    install
    assert_equal first, File.read(@project.path + 'project.pbxproj')
    assert_equal [@installer, @installer], calls
    saved = Xcodeproj::Project.open(@project.path)
    assert_equal 1, saved.root_object.package_references.size
    saved.targets.each do |target|
      expected = %w[Host Second].include?(target.name) ? %w[notifyvisitors notifyvisitorsNudges] : []
      assert_equal expected, target.package_product_dependencies.map(&:product_name)
      assert_equal expected, target.frameworks_build_phase.files.map(&:product_ref).compact.map(&:product_name)
    end
  end

  def test_reuses_tracker_package_and_repairs_missing_link
    package = @project.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
    package.repositoryURL = 'https://github.com/tagnpin/nvecta-ios-sdk'
    package.requirement = { 'kind' => 'exactVersion', 'version' => '1.0.9' }
    @project.root_object.package_references << package
    tracker = @project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
    tracker.package = package
    tracker.product_name = 'NVECTAAdTrackingSDK'
    @app.package_product_dependencies << tracker
    install
    @app.frameworks_build_phase.files.find(&:product_ref).remove_from_project
    install
    assert_equal [package], @project.root_object.package_references.to_a
    assert_equal [tracker.product_name, *RNNotifyVisitorsSPM::PRODUCTS], @app.package_product_dependencies.map(&:product_name)
    assert_equal 2, @app.frameworks_build_phase.files.count(&:product_ref)
  end

  def test_incompatible_pin_is_not_overwritten
    package = RNNotifyVisitorsSPM.package_for(@project)
    package.requirement = { 'kind' => 'exactVersion', 'version' => '1.0.8' }
    assert_raises(Pod::Informative) { install }
    assert_equal '1.0.8', package.requirement['version']
    assert_empty @app.package_product_dependencies
  end

  def test_rejects_duplicate_sdk_pod
    @aggregate.specs << Pod::Specification.new { |s| s.name = 'notifyvisitors' }
    assert_raises(Pod::Informative) { install }
    assert_empty @project.root_object.package_references
  end

  def test_rejects_overlapping_umbrella_product
    umbrella = @project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
    umbrella.package = RNNotifyVisitorsSPM.package_for(@project)
    umbrella.product_name = 'NVECTASDK'
    @app.package_product_dependencies << umbrella
    assert_raises(Pod::Informative) { install }
    assert_equal [umbrella], @app.package_product_dependencies.to_a
  end

  def test_rejects_duplicate_framework_links_without_deleting_them
    install
    duplicate = @project.new(Xcodeproj::Project::Object::PBXBuildFile)
    duplicate.product_ref = @app.package_product_dependencies.first
    @app.frameworks_build_phase.files << duplicate
    assert_raises(Pod::Informative) { install }
    assert_includes @app.frameworks_build_phase.files, duplicate
  end

  def test_disabled
    ENV.delete('NOTIFYVISITORS_USE_SPM')
    install
    assert_empty @project.root_object.package_references
  end
end
