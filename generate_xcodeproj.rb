#!/usr/bin/env ruby
# generate_xcodeproj.rb
#
# This script is provided for reference — the actual .xcodeproj is created by
# running `xcodegen` or opening the folder in Xcode 15+ (which auto-generates
# the project from the folder structure).
#
# The demo app uses the PixelTracker SDK as a local Swift Package dependency.
#
# Setup steps:
#   1. gem install xcodegen   (optional - Xcode can infer the project)
#   2. Open PixelTrackerDemo/ in Xcode 15+
#   3. Add local package: File > Add Package Dependencies > Add Local…
#      and select the PixelTracker/ folder
#   4. Build & Run

puts "See README.md for project setup instructions."
