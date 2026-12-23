# Loaded only by the React Native CocoaPods bridge's SwiftPM opt-in.
module RNNotifyVisitorsSPM
  URL = 'https://github.com/tagnpin/nvecta-ios-sdk.git'.freeze
  VERSION = '1.0.9'.freeze
  PRODUCTS = %w[notifyvisitors notifyvisitorsNudges].freeze
  REQUIREMENT = { 'kind' => 'exactVersion', 'version' => VERSION }.freeze

  # Chain the app's existing callback. CocoaPods has already saved its own
  # integration at this point, including on incremental installs.
  module PodfileHook
    def post_integrate!(installer)
      if ENV['NOTIFYVISITORS_USE_SPM'] == '1' || (defined?($RNNotifyVisitorsUseSPM) && $RNNotifyVisitorsUseSPM == true)
        RNNotifyVisitorsSPM.integrate(installer)
      end
      super
    end
  end

  def self.integrate(installer)
    apps = installer.aggregate_targets.flat_map do |aggregate|
      next [] unless aggregate.platform.name == :ios
      names = aggregate.specs.map { |spec| spec.root.name }
      next [] unless names.include?('react-native-notifyvisitors')

      targets = aggregate.user_targets.select { |target| target.symbol_type == :application }
      conflicts = names & PRODUCTS
      if targets.any? && conflicts.any?
        raise Pod::Informative, "NotifyVisitors: remove the #{conflicts.join(', ')} pods from #{aggregate.name} before enabling SwiftPM."
      end
      targets
    end

    changed_projects = []
    apps.uniq.group_by(&:project).each do |project, targets|
      package = package_for(project)
      changes = targets.map { |target| link_products(target, package) }
      changed_projects << project if changes.any?
    end
    changed_projects.each(&:save)
  end

  def self.package_for(project)
    packages = project.root_object.package_references.select do |ref|
      ref.respond_to?(:repositoryURL) &&
        ref.repositoryURL.to_s.match?(%r{\A(?:https?://github\.com/|git@github\.com:|ssh://git@github\.com/)tagnpin/nvecta-ios-sdk(?:\.git)?/?\z}i)
    end
    if packages.length > 1 || (packages.first && packages.first.requirement != REQUIREMENT)
      raise Pod::Informative, "NotifyVisitors: use one nvecta-ios-sdk reference at Exact Version #{VERSION} in #{project.path}."
    end
    return packages.first if packages.first

    package = project.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
    package.repositoryURL = URL
    package.requirement = REQUIREMENT.dup
    project.root_object.package_references << package
    package
  end

  def self.link_products(target, package)
    project = target.project
    dependencies = target.package_product_dependencies
    files = target.frameworks_build_phase.files
    existing = (dependencies.to_a + files.map(&:product_ref).compact).uniq(&:uuid)
    if existing.any? { |ref| ref.product_name == 'NVECTASDK' }
      raise Pod::Informative, "NotifyVisitors: unlink the overlapping NVECTASDK product from #{target.name} before enabling SwiftPM."
    end

    changed = false
    PRODUCTS.each do |name|
      matches = existing.select { |ref| ref.product_name == name }
      links = files.select { |file| file.product_ref&.product_name == name }
      if matches.size > 1 || links.size > 1 || (matches.first && matches.first.package != package)
        raise Pod::Informative, "NotifyVisitors: resolve conflicting #{name} package references on #{target.name}."
      end
      product = matches.first || project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
      unless dependencies.include?(product)
        product.package = package
        product.product_name = name
        dependencies << product
        changed = true
      end
      next unless links.empty?

      file = project.new(Xcodeproj::Project::Object::PBXBuildFile)
      file.product_ref = product
      files << file
      changed = true
    end
    changed
  end
end

Pod::Podfile.prepend(RNNotifyVisitorsSPM::PodfileHook)
