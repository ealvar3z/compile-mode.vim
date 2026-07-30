vim9script

import './helpers.vim' as h

def TestExecutableCompletion()
  var results = getcompletion('Compile ', 'cmdline')
  assert_true(!empty(results), 'expected executable completion candidates')
  for result in results
    assert_true(executable(result) == 1 || !empty(glob(result)), $'not executable or a file: {result}')
  endfor
enddef

def TestFileCompletion()
  var results = getcompletion('Compile cat ', 'cmdline')
  assert_true(!empty(results), 'expected file completion candidates')
  for result in results
    assert_true(!empty(glob(result)), $'not a file: {result}')
  endfor
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case(':Compile completes executables', TestExecutableCompletion),
    h.Case(':Compile completes files after an executable', TestFileCompletion),
  ]
enddef

defcompile
