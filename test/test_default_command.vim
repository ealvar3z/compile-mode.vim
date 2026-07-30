vim9script

import './helpers.vim' as h

def AcceptDefaultInput()
  feedkeys("\<CR>", 't')
enddef

def TestFiletypeDefault()
  var command = h.PrintCommand('hello world')
  h.Setup({default_command: {good: command}})
  &filetype = 'good'
  AcceptDefaultInput()
  h.Compile()
  assert_equal([command, 'hello world'], h.Output())
enddef

def DefaultCommand(): string
  return h.PrintCommand('hello world')
enddef

def TestFunctionDefault()
  var command = h.PrintCommand('hello world')
  h.Setup({default_command: DefaultCommand})
  AcceptDefaultInput()
  h.Compile()
  assert_equal([command, 'hello world'], h.Output())
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case('default_command supports a filetype dictionary', TestFiletypeDefault),
    h.Case('default_command supports a function', TestFunctionDefault),
  ]
enddef

defcompile
