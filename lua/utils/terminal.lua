local M = {}

local function right_bottom()
	local columns = vim.o.columns
	local lines = vim.o.lines
	return {
		width = math.floor(columns * 0.5),
		height = math.floor(lines * 0.45),
		row = math.floor(lines * 0.55) - 2,
		col = math.floor(columns * 0.5),
	}
end

function M.term_select()
	local toggleterm = require("toggleterm.terminal")
	Snacks.picker.select(toggleterm.get_all(), {
		format_item = function(item)
			if item.display_name ~= nil then
				return item.display_name:match("^%s*(.-)%s*$")
			else
				return item.name:match("([^;]+)")
			end
		end,
		prompt = "Please select a terminal to open (or focus)",
	}, function(item)
		if item ~= nil then
			item:toggle()
		end
	end)
end

function M.get_terminal(cmd, opts)
	opts = opts or {}
	local toggleterm = require("toggleterm.terminal")
	return toggleterm.find(function(term)
		return term.display_name ~= nil and term.display_name == opts.name
	end) or toggleterm.Terminal:new({
		cmd = cmd,
		dir = opts.cwd,
		display_name = opts.name,
		float_opts = opts.float_opts or {},
	})
end

function M.toggleterm()
	local term = M.get_terminal(nil, { name = " Terminal ", float_opts = right_bottom() })
	term:toggle()
end

--- 隐藏当前所在的终端窗口（悬浮/分割均可），若当前不是终端则关闭最近打开的终端
function M.hide()
	local cur = vim.api.nvim_get_current_buf()
	local toggleterm = require("toggleterm.terminal")

	for _, term in ipairs(toggleterm.get_all(true)) do
		if term.bufnr == cur and term:is_open() then
			return term:close()
		end
	end

	-- 当前 buffer 是终端但不归 toggleterm 管理
	if vim.bo[cur].buftype == "terminal" then
		vim.cmd("hide")
		return
	end

	-- 光标不在终端时，隐藏最近打开的终端
	local latest
	for _, term in ipairs(toggleterm.get_all(true)) do
		if term:is_open() and (latest == nil or term.id > latest.id) then
			latest = term
		end
	end
	if latest then
		latest:close()
	end
end

function M.lazyterm(cmd, opts)
	opts = opts or {}
	if cmd == nil then
		return M.toggleterm()
	else
		opts.name = cmd[1]
		return M.terminal(table.concat(cmd, " "), opts)
	end
end

function M.terminal(cmd, opts)
	M.get_terminal(cmd, opts):open()
end

function M.output(cmd)
	local term = M.get_terminal(nil, { name = " Output ", float_opts = right_bottom() })
	term:open()
	if cmd ~= nil then
		term:clear()
	end
	vim.defer_fn(function()
		term:send(cmd)
	end, 1000)
end

function M.float(cmd)
	local term = M.get_terminal(nil, { name = " Float " })
	term:open()
	if cmd ~= nil then
		term:clear()
	end
	vim.defer_fn(function()
		term:send(cmd)
	end, 1000)
end
return M
