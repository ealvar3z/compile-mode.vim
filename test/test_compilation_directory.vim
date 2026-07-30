vim9script

import './helpers.vim' as h

def TestUsesCurrentDirectory()
  var command = h.PwdCommand()
  h.Compile(command)
  assert_equal([command, h.ROOT], h.Output())
enddef

def TestUsesConfiguredDirectory()
  var command = h.PwdCommand()
  var parent = fnamemodify(h.ROOT, ':h')
  g:compilation_directory = parent
  h.Compile(command)
  assert_equal([command, parent], h.Output())
enddef

def TestUnsetsConfiguredDirectory()
  g:compilation_directory = fnamemodify(h.ROOT, ':h')
  h.Compile(h.PwdCommand())
  assert_false(exists('g:compilation_directory'))
enddef

def TestRecompileReusesDirectory()
  var command = h.PwdCommand()
  h.Compile(command)
  assert_equal([command, h.ROOT], h.Output())

  execute 'cd ' .. fnameescape(fnamemodify(h.ROOT, ':h'))
  h.Recompile()
  assert_equal([command, h.ROOT], h.Output())

  g:compilation_directory = fnamemodify(h.ROOT, ':h')
  h.Recompile()
  assert_equal([command, h.ROOT], h.Output())
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case(':Compile uses the current working directory', TestUsesCurrentDirectory),
    h.Case(':Compile honors g:compilation_directory', TestUsesConfiguredDirectory),
    h.Case(':Compile consumes g:compilation_directory', TestUnsetsConfiguredDirectory),
    h.Case(':Recompile reuses the last compilation directory', TestRecompileReusesDirectory),
  ]
enddef

defcompile
