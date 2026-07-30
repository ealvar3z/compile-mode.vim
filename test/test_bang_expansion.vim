vim9script

import './helpers.vim' as h

const FILENAME = 'somefile'

def TestExpandsPercent()
  h.Setup({bang_expansion: true})
  execute 'edit ' .. FILENAME
  var command = h.PrintCommand('%')
  h.Compile(command)
  assert_equal([h.PrintCommand(FILENAME), FILENAME], h.Output())
enddef

def TestEscapedPercent()
  h.Setup({bang_expansion: true})
  execute 'edit ' .. FILENAME
  var command = h.PrintCommand('\%')
  h.Compile(command)
  assert_equal([h.PrintCommand('%'), '%'], h.Output())
enddef

def TestExpansionBeforeBufferFocus()
  h.Setup({
    bang_expansion: true,
    focus_compilation_buffer: true,
  })
  execute 'edit ' .. FILENAME
  h.Compile(h.PrintCommand('%'))
  assert_equal([h.PrintCommand(FILENAME), FILENAME], h.Output())
  assert_equal(h.BUFFER_NAME, expand('%:t'))
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case('bang_expansion expands percent in a command', TestExpandsPercent),
    h.Case('bang_expansion preserves an escaped percent', TestEscapedPercent),
    h.Case('bang expansion uses the source file before focusing compilation', TestExpansionBeforeBufferFocus),
  ]
enddef

defcompile
