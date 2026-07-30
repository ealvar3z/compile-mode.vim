vim9script

import './helpers.vim' as h

def TestAutoScrollEnabled()
  h.Compile("printf '\\n\\n\\n'")
  var buffer = h.CompilationBufnr()
  var window = bufwinid(buffer)
  assert_true(window > 0)
  assert_equal(len(getbufline(buffer, 1, '$')), getcurpos(window)[1])
enddef

def TestAutoScrollDisabled()
  h.Setup({auto_scroll: false})
  h.Compile("printf '\\n\\n\\n'")
  var window = bufwinid(h.CompilationBufnr())
  assert_true(window > 0)
  assert_equal(5, getcurpos(window)[1])
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case('auto_scroll moves to the bottom when enabled', TestAutoScrollEnabled),
    h.Case('auto_scroll preserves the first output line when disabled', TestAutoScrollDisabled),
  ]
enddef

defcompile
