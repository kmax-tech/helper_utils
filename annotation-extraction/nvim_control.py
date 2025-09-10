import pynvim

import config as cfg

# synchronize sioyek highlights with display in neovim buffer

# testing how to move cursor in attached neovim instance

# Connect to Neovim instance running on the given socket
nvim = pynvim.attach("socket", path="/tmp/nvim.sock")

# Get the list of all open buffers
buffers = nvim.current.buffer
buffers[0] = "replace first line"
nvim.current.window.cursor = (100, 0)


# # Print out information about each buffer
# for buffer in buffers:
#     print(f"Buffer ID: {buffer.number} | Name: {buffer.name}")

buffers[0].nvim_win_set_cursor(0, {42, 0})
# Open a file
nvim.command("edit example.txt")

# Move to line 42
nvim.command("normal! 2G")

# Get the current line content
current_line = nvim.current.line
print(f"Line 42 content: {current_line}")
