vim9script

import './helpers.vim' as h

def TestCdLine()
  var text = h.SunAdaError('directory_change_makefile', 1, 1)
  h.Compile($'cd test/fixtures && echo {h.QuoteForEcho(text)}')
  execute 'silent NextError'
  h.Wait(100)
  h.AssertAtLocus('directory_change_makefile', 1, 1)
enddef

def TestMakeEnteringDirectory()
  h.Compile('make -w -C test/fixtures -f directory_change_makefile error')
  execute 'silent NextError'
  h.Wait(100)
  h.AssertAtLocus('directory_change_makefile', 1, 1)
enddef

def SetupCustomMatcher()
  h.Setup({
    directory_change_matchers: [
      {regex: '@\(\S\+\)\( !\)\?$', filename: 1, leaving: 2},
    ],
  })
enddef

def TestCustomEnteringMatcher()
  SetupCustomMatcher()
  var text = h.SunAdaError('directory_change_makefile', 1, 1)
  h.Compile($'echo @test/fixtures && echo {h.QuoteForEcho(text)}')
  execute 'silent NextError'
  h.Wait(100)
  h.AssertAtLocus('directory_change_makefile', 1, 1)
enddef

def TestCustomLeavingMatcher()
  SetupCustomMatcher()
  var text = h.SunAdaError('README.md', 1, 1)
  h.Compile($'echo @test/fixtures && echo @test/fixtures ! && echo {h.QuoteForEcho(text)}')
  execute 'silent NextError'
  h.Wait(100)
  h.AssertAtLocus('README.md', 1, 1)
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case('directory parsing recognizes cd output', TestCdLine),
    h.Case('directory parsing recognizes make entering-directory output', TestMakeEnteringDirectory),
    h.Case('custom directory matchers recognize entering a directory', TestCustomEnteringMatcher),
    h.Case('custom directory matchers recognize leaving a directory', TestCustomLeavingMatcher),
  ]
enddef

defcompile
