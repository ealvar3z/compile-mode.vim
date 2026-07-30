vim9script

import './helpers.vim' as h

def NextError(count: number = 1)
  execute $'silent {count > 1 ? string(count) : ""}NextError'
  h.Wait(100)
enddef

def PrevError()
  execute 'silent PrevError'
  h.Wait(100)
enddef

def TestDefaultMatcher()
  var text = h.MavenError('README.md', 1, 1)
  h.CompileError(text)
  h.AssertQuickfixError('README.md', 1, 1, text)
enddef

def TestCustomMatcher()
  h.Setup({
    error_regexp_table: {
      typescript: {
        regex: '^\(.\+\)(\([1-9][0-9]*\),\([1-9][0-9]*\)): error TS[1-9][0-9]*:',
        filename: 1,
        row: 2,
        col: 3,
      },
    },
  })
  var text = h.TypeScriptError('test/fixtures/directory_change_makefile', 1, 1)
  h.CompileError(text)
  h.AssertQuickfixError('directory_change_makefile', 1, 1, text)
enddef

def TestJumpToLocus()
  var text = h.SunAdaError('README.md', 1, 1)
  h.CompileError(text)
  NextError()
  h.AssertAtLocus('README.md', 1, 1)
enddef

def TestUsesCurrentWindow()
  var text = h.SunAdaError('README.md', 1, 1)
  h.CompileError(text)
  var original = win_getid()
  NextError()
  assert_equal(original, win_getid())
enddef

def TestReusesExistingFileWindow()
  execute 'edit README.md'
  var original = win_getid()
  h.CompileError(h.SunAdaError('README.md', 1, 1))
  wincmd w
  NextError()
  assert_equal(original, win_getid())
enddef

def TestSplitsWithoutFileWindow()
  h.CompileError(h.SunAdaError('README.md', 1, 1))
  execute 'buffer ' .. h.CompilationBufnr()
  only
  var original = win_getid()
  NextError()
  assert_notequal(original, win_getid())
enddef

def TestUnsavedTargetDoesNotError()
  var text = h.SunAdaError('README.md', 1, 1)
  h.CompileErrors([text, text])
  NextError()
  &modified = true
  NextError()
  h.AssertAtLocus('README.md', 1, 1)
enddef

def TestCountSkipsErrors()
  var expected = h.SunAdaError('README.md', 1, 1)
  h.CompileErrors([
    h.SunAdaError('LICENSE', 1, 1),
    h.SunAdaError('LICENSE', 2, 1),
    expected,
  ])
  NextError(3)
  h.AssertAtLocus('README.md', 1, 1)
enddef

def TestCircularNext()
  h.Setup({use_circular_error_navigation: true})
  var first = h.SunAdaError('README.md', 1, 1)
  var second = h.SunAdaError('LICENSE', 1, 1)
  h.CompileErrors([first, second])
  NextError()
  h.AssertAtLocus('README.md', 1, 1)
  NextError()
  h.AssertAtLocus('LICENSE', 1, 1)
  NextError()
  h.AssertAtLocus('README.md', 1, 1)
enddef

def TestCircularPrev()
  h.Setup({use_circular_error_navigation: true})
  h.CompileErrors([
    h.SunAdaError('README.md', 1, 1),
    h.SunAdaError('LICENSE', 1, 1),
  ])
  NextError()
  PrevError()
  h.AssertAtLocus('LICENSE', 1, 1)
enddef

def TestCircularCount()
  h.Setup({use_circular_error_navigation: true})
  h.CompileErrors([
    h.SunAdaError('README.md', 1, 1),
    h.SunAdaError('LICENSE', 1, 1),
    h.SunAdaError('.gitignore', 1, 1),
  ])
  NextError()
  NextError(4)
  h.AssertAtLocus('LICENSE', 1, 1)
enddef

def TestMoveToError()
  var text = h.SunAdaError('README.md', 1, 1)
  h.CompileError(text)
  execute 'buffer ' .. h.CompilationBufnr()
  execute 'silent CompileNextError'
  h.Wait(100)
  h.AssertCursorAtError(text)
enddef

def TestMoveToNextFile()
  var first = h.SunAdaError('LICENSE', 1, 1)
  var same_file = h.SunAdaError('LICENSE', 2, 1)
  var second = h.SunAdaError('README.md', 1, 1)
  h.CompileErrors([first, same_file, second])
  execute 'buffer ' .. h.CompilationBufnr()
  execute 'silent CompileNextError'
  h.Wait(100)
  h.AssertCursorAtError(first)
  execute 'silent CompileNextFile'
  h.Wait(100)
  h.AssertCursorAtError(second)
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case('error parsing uses default regexes', TestDefaultMatcher),
    h.Case('error parsing supports custom regexes', TestCustomMatcher),
    h.Case('NextError jumps to an error locus', TestJumpToLocus),
    h.Case('NextError uses the current non-compilation window', TestUsesCurrentWindow),
    h.Case('NextError reuses a window showing the target file', TestReusesExistingFileWindow),
    h.Case('NextError splits when the target file has no window', TestSplitsWithoutFileWindow),
    h.Case('jumping twice tolerates an unsaved target', TestUnsavedTargetDoesNotError),
    h.Case('NextError respects a count', TestCountSkipsErrors),
    h.Case('circular NextError wraps from last to first', TestCircularNext),
    h.Case('circular PrevError wraps from first to last', TestCircularPrev),
    h.Case('circular navigation respects a wrapped count', TestCircularCount),
    h.Case('CompileNextError moves within the compilation buffer', TestMoveToError),
    h.Case('CompileNextFile skips errors from the same file', TestMoveToNextFile),
  ]
enddef

defcompile
