local function toggle_provider(provider_name)
  local agentic = require("agentic")
  local registry = require("agentic.session_registry")
  local visible = registry.visible_here()
  if visible and visible.provider_name == provider_name then
    agentic.close()
    return
  end
  for _, session in ipairs(registry.list()) do
    if session.provider_name == provider_name then
      registry.show_session(session.session_key)
      return
    end
  end
  agentic.new_session({ provider = provider_name })
end

-- little-coder has no native ACP (itayinbarr/little-coder#58): this machine
-- needs pi-acp on PATH and the PI_ACP_PI_COMMAND wrapper script. The nvim
-- config may be synced to machines without either, so guard the keymap.
local function toggle_little_coder()
  local wrapper = vim.fn.expand("~/.local/bin/little-coder-acp")
  local missing = {}
  if vim.fn.executable("pi-acp") ~= 1 then
    table.insert(missing, "  - pi-acp not on PATH:  npm install -g pi-acp")
  end
  if vim.fn.executable("little-coder") ~= 1 then
    table.insert(missing, "  - little-coder not on PATH:  install it (see github.com/itayinbarr/little-coder)")
  end
  if vim.fn.filereadable(wrapper) ~= 1 then
    table.insert(missing,
      "  - ACP wrapper missing at " .. wrapper .. "; create it with:\n" ..
      "      #!/usr/bin/env bash\n" ..
      "      exec little-coder --thinking high --model strata/qwen4 \"$@\"\n" ..
      "    then: chmod +x " .. wrapper)
  end
  if #missing > 0 then
    vim.notify(
      "little-coder ACP is not set up on this machine:\n" .. table.concat(missing, "\n") ..
      "\nSee itayinbarr/little-coder#58 and docs/zed-acp.md for details.",
      vim.log.levels.ERROR,
      { title = "Agentic Little-Coder" }
    )
    return
  end
  toggle_provider("little-coder-acp")
end

return {
  {
    "carlos-algms/agentic.nvim",
    init = function()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "AgenticChat", "AgenticInput", "AgenticCode", "AgenticFiles", "AgenticTodos", "AgenticDiagnostics" },
        callback = function(args)
          if vim.g.colors_name then
            vim.cmd.colorscheme(vim.g.colors_name)
          end
          vim.keymap.set({ "n", "i" }, "<C-c>", function() require("agentic").stop_generation() end, {
            buffer = args.buf,
            desc = "Stop Agentic generation",
          })
        end,
      })
    end,
    --- @type agentic.PartialUserConfig
    opts = {
      provider = "claude-agent-acp",
      file_picker = {
        auto_trigger = false,
      },
      slash_commands = {
        auto_trigger = false,
      },
      -- Custom providers go under `acp_providers` (NOT `providers` -- that
      -- key is silently ignored and the health check screams "not found").
      -- "pi-acp" itself is built-in (command = "pi-acp", global npm package).
      -- little-coder has no native ACP (itayinbarr/little-coder#58), so we
      -- bridge it through pi-acp via PI_ACP_PI_COMMAND -> wrapper script that
      -- adds the default model flags (~/.zshrc.local: --thinking high --model strata/qwen4).
      acp_providers = {
        ["little-coder-acp"] = {
          name = "Little-Coder ACP",
          command = "pi-acp",
          env = {
            PI_ACP_PI_COMMAND = vim.fn.expand("~") .. "/.local/bin/little-coder-acp",
            PI_SKIP_VERSION_CHECK = "1",
          },
        },
      },
  },
  keys = {
    {
      "<leader>at",
      function() require("agentic").toggle() end,
      mode = { "n", "v" },
      desc = "Toggle Agentic Chat",
    },
    {
      "<leader>ac",
      function() toggle_provider("claude-agent-acp") end,
      mode = { "n", "v" },
      desc = "Agentic Claude",
    },
    {
      "<leader>ao",
      function() toggle_provider("opencode-acp") end,
      mode = { "n", "v" },
      desc = "Agentic OpenCode",
    },
    {
      "<leader>ag",
      function() toggle_provider("cursor-acp") end,
      mode = { "n", "v" },
      desc = "Agentic Cursor",
    },
    {
      "<leader>ap",
      function() toggle_provider("pi-acp") end,
      mode = { "n", "v" },
      desc = "Agentic Pi",
    },
    {
      "<leader>al",
      toggle_little_coder,
      mode = { "n", "v" },
      desc = "Agentic Little-Coder",
    },
    {
      "<leader>aa",
      function() require("agentic").add_selection_or_file_to_context() end,
      mode = { "n", "v" },
      desc = "Add file or selection to Agentic context",
    },
    {
      "<leader>an",
      function() require("agentic").new_session() end,
      mode = { "n", "v" },
      desc = "New Agentic Session",
    },
    {
      "<leader>ar",
      function() require("agentic").restore_session() end,
      desc = "Restore Agentic Session",
      silent = true,
      mode = { "n", "v" },
    },
    {
      "<leader>ad",
      function() require("agentic").add_current_line_diagnostics() end,
      desc = "Add line diagnostics to Agentic",
      mode = { "n" },
    },
    {
      "<leader>aD",
      function() require("agentic").add_buffer_diagnostics() end,
      desc = "Add buffer diagnostics to Agentic",
      mode = { "n" },
    },
  },
  },
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      local prev = opts.enabled
      opts.enabled = function()
        if vim.bo.filetype == "AgenticInput" then
          return false
        end
        if type(prev) == "function" then
          return prev()
        end
        return true
      end
    end,
  },
}
