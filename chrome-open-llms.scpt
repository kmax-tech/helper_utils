
-- Problem with this config cannot access the profile information

-- Chrome AI Sites Launcher Script
-- This script opens ChatGPT and Claude AI in Chrome, but only if they're not already open

-- Configuration: Set which Chrome profile to use
set chromeProfile to "Profile 2"

-- Configuration: Define the URLs we want to ensure are open
set urlsToOpen to {"https://chat.openai.com", "https://claude.ai"}

-- Main script execution
tell application "Google Chrome"
	-- Bring Chrome to the foreground
	activate
	
	-- Initialize flag to track if we found any of our target URLs
	set foundWindow to false
	
	-- Check all existing Chrome windows and tabs
	-- Loop through each open window
	repeat with w in windows
		-- Loop through each tab in the current window
		repeat with t in tabs of w
			-- Check if this tab's URL matches any of our target URLs
			if URL of t is in urlsToOpen then
				-- Found at least one of our URLs, so mark as found
				set foundWindow to true
			end if
		end repeat
	end repeat
	
	-- Only open URLs if we didn't find them already open
	if foundWindow is false then
		-- Use shell command to open Chrome with specific profile and URLs
		-- This approach ensures we use the correct Chrome profile
		do shell script "open -na 'Google Chrome' --args --profile-directory=\"" & chromeProfile & "\" " & (quoted form of (item 1 of urlsToOpen)) & " " & (quoted form of (item 2 of urlsToOpen))
		-- Command breakdown:
		-- open -na 'Google Chrome' = Open Chrome in new instance if needed
		-- --args = Pass arguments to Chrome
		-- --profile-directory="Profile 2" = Use specific Chrome profile
		-- The quoted form portions safely pass the URLs as arguments
	end if
end tell