---@type vim.lsp.Config
return {
  handlers = {
    ['experimental/serverStatus'] = function(err, status, ctx)
      -- Indexing can invalidate the initial request. Refresh visible buffers with hints enabled.
      if not err and status and status.quiescent then
        vim.lsp.handlers['workspace/inlayHint/refresh'](nil, nil, ctx)
      end
    end,
  },
}
