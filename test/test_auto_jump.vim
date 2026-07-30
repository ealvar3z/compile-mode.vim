vim9script

import './helpers.vim' as h

def SetupAutoJump()
  h.Setup({auto_jump_to_first_error: true})
enddef

def TestJumpsWhenErrorAppears()
  SetupAutoJump()
  h.CompileError(h.SunAdaError('README.md', 1, 1))
  h.AssertAtLocus('README.md', 1, 1)
enddef

def TestMultipleErrorsJumpOnce()
  SetupAutoJump()
  h.CompileErrors([
    h.SunAdaError('README.md', 1, 1),
    h.SunAdaError('README.md', 2, 1),
  ])
  h.AssertAtLocus('README.md', 1, 1)
enddef

def TestDoesNotTrapFocus()
  SetupAutoJump()
  h.CompileErrors([
    h.SunAdaError('README.md', 1, 1),
    h.SunAdaError('README.md', 2, 1),
  ])
  h.AssertAtLocus('README.md', 1, 1)
  var before = bufnr()
  wincmd w
  h.Wait(100)
  assert_notequal(before, bufnr())
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case('auto_jump_to_first_error jumps when an error appears', TestJumpsWhenErrorAppears),
    h.Case('auto_jump_to_first_error jumps once with multiple errors', TestMultipleErrorsJumpOnce),
    h.Case('auto_jump_to_first_error does not trap focus', TestDoesNotTrapFocus),
  ]
enddef

defcompile
