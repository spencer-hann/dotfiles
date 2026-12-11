vim.pack.add({
	"https://github.com/rebelot/kanagawa.nvim",
	"https://github.com/savq/melange-nvim",
	"https://github.com/sainnhe/gruvbox-material",
	"https://github.com/catppuccin/nvim",
	"https://github.com/metalelf0/kintsugi-nvim",
})

---@type string
local _current_colorscheme = ''
local function _set(name)
        if name == _current_colorscheme then return end
        vim.cmd.colorscheme(name)
        _current_colorscheme = name
        print(name)
end

---@diagnostic disable-next-line: unused-local, unused-function
local function nvim_default() _set('default') end

local function gruv_setup(transparent, contrast)
        return function()
                -- -- Important!!
                -- if has('termguicolors') then
                --   set termguicolors
                -- end

                -- For dark version.
                vim.cmd("set background=dark")

                vim.g.gruvbox_material_enable_italic = 1
                vim.g.gruvbox_material_transparent_background = transparent
                -- vim.g.gruvbox_material_transparent_background = 2

                -- Set contrast.
                -- Available values: 'hard', 'medium', 'soft'
                vim.g.gruvbox_material_background = contrast

                -- For better performance
                vim.g.gruvbox_material_better_performance = 1
                -- let g:gruvbox_material_better_performance = 1

                _set("gruvbox-material")
        end  -- gruvbox
end  -- gruvbox

local scheme_list = {
    -- ordering / index keys
    "catppuccin",
    "kanagawa-wave",
    "kanagawa-dragon",
    "gruvbox-material-medium",
    "gruvbox-material-hard",
    "kintsugi-flared",
    "melange",

    -- keyed/named lookups
    ["catppuccin"] = function() _set("catppuccin") end,  -- same as mocha?
    ["kanagawa-wave"] = function() _set("kanagawa-wave") end,
    ["kanagawa-dragon"] = function() _set("kanagawa-dragon") end,
    ["gruvbox-material-medium"] = gruv_setup(0, "medium"),
    ["gruvbox-material-hard"] = gruv_setup(1, "hard"),
    -- ["gruvbox-material-soft"] = gruv_setup(2, "soft"),
    ["kintsugi-flared"] = function() _set("kintsugi-flared") end,
    -- ["kintsugi-dark"] = function() _set("kintsugi-dark") end,
    ["melange"] = function() _set("melange") end,
}


---@param start string | nil
---@return table
local function create_colorscheme_iterator(start)
    local i = 1
    if start then
        local found = false
        for index, name in ipairs(scheme_list) do
            if name == start then
                i = index
                found = true
                break
            end
        end
        assert(found, "Unknown colorscheme: " .. start)
    end
    return {
        current = function() scheme_list[scheme_list[i]]() end,
        next = function()
            i = 1 + i % #scheme_list
            scheme_list[scheme_list[i]]()
        end,
        prev = function()
            i = (i > 1) and i - 1 or #scheme_list
            scheme_list[scheme_list[i]]()
        end,
    }
end


scheme_list["gruvbox-material-medium"]()  -- gruvbox has special setup that needs to happen always?; unclear
vim.cmd("redraw")  -- redraw UI to clear command/message output


local default_color_iter = create_colorscheme_iterator()
default_color_iter.next()  -- start off with default+1

local c_color_iter = create_colorscheme_iterator("gruvbox-material-medium")
local py_color_iter = create_colorscheme_iterator("kanagawa-wave")
local lua_color_iter = create_colorscheme_iterator("kanagawa-wave")
local md_color_iter = create_colorscheme_iterator("catppuccin")

local color_iterators = {
    py = py_color_iter,
    c = c_color_iter,
    h = c_color_iter,
    cc = c_color_iter,
    hh = c_color_iter,
    hpp = c_color_iter,
    cpp = c_color_iter,
    lua = lua_color_iter,
    md = md_color_iter,
}

local noop_color_iter = {
    current = function() end,
    next = function() end,
    prev = function() end,
}

local function get_color_iterator()
    if vim.bo.buftype == "terminal" then
        return noop_color_iter
    end
    local extension = vim.fn.expand('%:e')
    return color_iterators[extension] or default_color_iter
end


vim.api.nvim_create_autocmd(
        'BufEnter',
        { callback = function() get_color_iterator().current() end }
)
vim.keymap.set(
        "n",
        "<leader>c",
        function() return get_color_iterator().next() end,
        { desc = "next [c]olorscheme" }
)
vim.keymap.set(
        "n",
        "<leader>C",
        function() return get_color_iterator().prev() end,
        { desc = "previous [C]olorscheme" }
)
