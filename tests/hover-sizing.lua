-- Run with the configured editor: nix run .#nvim -- --headless -c 'luafile tests/hover-sizing.lua'
local api = vim.api

vim.schedule(function()
  local ok, err = pcall(function()
    vim.cmd('syntax on')

    local cases = {
      { name = 'foo', signature = 'pub fn foo(&mut self, value: u64)' },
      { name = 'bar', signature = 'pub fn bar(&self) -> u64' },
    }

    for _, case in ipairs(cases) do
      local _, win = vim.lsp.util.open_floating_preview({
        '```rust',
        'example::Foo',
        '```',
        '',
        '```rust',
        case.signature,
        '```',
      }, 'markdown', {})

      -- The bug measures stale concealment state before the first redraw.
      -- Assert against the rendered content, without resizing the window.
      vim.cmd('redraw!')
      local height = api.nvim_win_get_height(win)
      local content_height = api.nvim_win_text_height(win, {}).all
      assert(content_height == 3, case.name .. ': expected receiver, separator, and signature')
      assert(height >= content_height,
        ('%s: hover clips content: %d rows for %d rendered rows'):format(case.name, height, content_height))
      assert(height < 10, case.name .. ': hover should still size automatically')
      api.nvim_win_close(win, true)
    end
  end)

  if not ok then
    io.stderr:write(tostring(err) .. '\n')
    vim.cmd('cquit 1')
  end

  io.stdout:write('PASS: hovers fit with automatic sizing\n')
  vim.cmd('qa!')
end)
