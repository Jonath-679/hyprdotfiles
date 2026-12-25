--- https://github.com/folke/snacks.nvim

return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,

    ---@type snacks.Config
    opts = {
        bigfile = { enabled = true },
        dashboard = { enabled = true },
        explorer = { enabled = true },
        indent = { enabled = true },
        input = { enabled = true },
        picker = { enabled = true, sources={explorer={layout={cycle=false}, hidden=true}}},
        notifier = { enabled = true, timeout = 5000 },
        quickfile = { enabled = true },
        scope = { enabled = true },
        scroll = { enabled = true }, -- smooth animation
        statuscolumn = { enabled = true },
        words = { enabled = true },
        image = { enabled = true },
    },
    keys = {
        -- Top Pickers & Explorer
        { "<leader><leader>", function() Snacks.picker.smart() end, desc = "Find Files" },
        { "<leader>ff", function() Snacks.picker.files() end, desc = "Find Files" },
        { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Find Buffers" },
        { "<leader>fg", function() Snacks.picker.grep() end, desc = "Find Grep" },
        { "<leader>e", function() Snacks.explorer() end, desc = "Explorer" },
        { "<leader>:", function() Snacks.picker.command_history() end, desc = "Command History" },
        { "<leader>n", function() Snacks.picker.notifications() end, desc = "Notification History" },

        -- git
        { "<leader>gg", function() Snacks.lazygit() end, desc = "Open Lazygit" },
        { "<leader>gl", function() Snacks.lazygit.log() end, desc = "Open Lazygit Log" },
    }
}

