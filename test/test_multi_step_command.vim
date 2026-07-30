vim9script

import './helpers.vim' as h

def TestStreamsOutput()
  var command = h.MultiStepCommand('hello', 'goodbye', 1)
  h.Compile(command, false)
  h.Wait(100)
  assert_equal([command, 'hello'], h.Output(false))
  h.WaitForCompilation()
  assert_equal([command, 'hello', 'goodbye'], h.Output())
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case('multi-step commands stream output incrementally', TestStreamsOutput),
  ]
enddef

defcompile
