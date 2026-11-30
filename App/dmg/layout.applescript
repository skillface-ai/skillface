-- The installer window: no toolbar, 600x400 of content on the background, 128pt icons placed on
-- background.svg's drop target. Run by pack.sh with the mounted disk's name.
on run argv
	set diskName to item 1 of argv
	tell application "Finder"
		tell disk diskName
			open
			set current view of container window to icon view
			set toolbar visible of container window to false
			set statusbar visible of container window to false
			-- Bounds are the whole window: 600 wide, and 400 of content under the title bar.
			set the bounds of container window to {200, 120, 800, 548}
			set options to the icon view options of container window
			set arrangement of options to not arranged
			set icon size of options to 128
			set text size of options to 13
			set background picture of options to file ".background:background.tiff"
			set position of item "Skillface.app" of container window to {160, 185}
			set position of item "Applications" of container window to {440, 185}
			-- Closing and reopening is what makes Finder write .DS_Store.
			close
			open
			update without registering applications
			delay 2
			close
		end tell
	end tell
end run
