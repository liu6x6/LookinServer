Pod::Spec.new do |spec|
  spec.name         = "LookinServerMac"
  spec.version      = "1.2.8"
  spec.summary      = "The macOS framework of Lookin."
  spec.description  = "Embed this framework into your macOS project to enable Lookin mac app."
  spec.homepage     = "https://lookin.work"
  spec.license      = "GPL-3.0"
  spec.author       = { "Li Kai" => "lookin@lookin.work" }
  spec.osx.deployment_target  = "10.14"
  spec.default_subspecs = "Core"
  spec.source       = { :git => "https://github.com/QMUI/LookinServer.git", :tag => "1.2.8"}
  spec.framework  = "AppKit"
  spec.requires_arc = true

  spec.subspec "Core" do |ss|
    ss.source_files = [
      "LookinServerMac/Classes/**/*", 
      "Src/Base/**/*", 
      "Src/Main/Shared/**/*",
      "Src/Main/Shared/LookinDefines.h",
      "Src/Main/Server/Others/LookinServerDefines.h",
      "Src/Main/Server/Category/NSObject+LookinServer.{h,m}"
    ]
    ss.pod_target_xcconfig = {
       "GCC_PREPROCESSOR_DEFINITIONS" => "$(inherited) SHOULD_COMPILE_LOOKIN_SERVER=1 TARGET_OS_OSX=1"
    }
  end
end
