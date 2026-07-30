vim9script

import './helpers.vim' as h

def StartLongCompilation()
  h.Compile(h.MultiStepCommand('started', 'should-not-appear', 10), false)
  h.Wait(100)
enddef

def TestShowsInterruptionMessage()
  StartLongCompilation()
  h.Interrupt()
  var lines = h.AllOutput()
  assert_match('^Compilation interrupted at ', lines[-1])
enddef

def TestStopsJobOutput()
  StartLongCompilation()
  h.Interrupt()
  h.Wait(200)
  assert_equal(-1, index(h.AllOutput(), 'should-not-appear'))
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case('interrupting shows an interruption message', TestShowsInterruptionMessage),
    h.Case('interrupting stops further job output', TestStopsJobOutput),
  ]
enddef

defcompile
