vim9script

import './helpers.vim' as h

def TestCompileRuns()
  var command = h.PrintCommand('hello world')
  h.Compile(command)
  assert_equal([command, 'hello world'], h.Output())
enddef

def TestRecompileRunsLastCommand()
  var command = h.PrintCommand('hello world')
  h.Compile(command)
  var expected = h.Output()
  h.Recompile()
  assert_equal(expected, h.Output())
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case(':Compile runs a command and creates an output buffer', TestCompileRuns),
    h.Case(':Recompile reruns the latest command', TestRecompileRunsLastCommand),
  ]
enddef

defcompile
