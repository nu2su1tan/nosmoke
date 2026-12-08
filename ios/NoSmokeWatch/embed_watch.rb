# Встраивает приложение для Apple Watch в iPhone-приложение.
# Сначала установите платформу watchOS: Xcode → Settings → Components
# (около 4 ГБ). Затем из папки проекта: ruby ios/NoSmokeWatch/embed_watch.rb
require 'xcodeproj'

proj = Xcodeproj::Project.open(File.expand_path('../Runner.xcodeproj', __dir__))
runner = proj.targets.find { |t| t.name == 'Runner' }
watch = proj.targets.find { |t| t.name == 'NoSmokeWatch' }
if runner.build_phases.any? { |p| p.display_name == 'Embed Watch Content' }
  puts 'Already embedded'
  exit
end
runner.add_dependency(watch)
embed = proj.new(Xcodeproj::Project::Object::PBXCopyFilesBuildPhase)
embed.name = 'Embed Watch Content'
embed.dst_path = '$(CONTENTS_FOLDER_PATH)/Watch'
embed.dst_subfolder_spec = '16'
embed.add_file_reference(watch.product_reference).settings =
  { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
# До скрипта Flutter «Thin Binary», иначе Xcode находит цикл.
thin = runner.build_phases.index { |p| p.display_name == 'Thin Binary' }
runner.build_phases.insert(thin, embed)
proj.save
puts 'Apple Watch app embedded'
