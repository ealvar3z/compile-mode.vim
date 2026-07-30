vim9script

import './helpers.vim' as h

def TestSetsEnvironmentVariable()
  h.Setup({environment: {TESTING: 'some value'}})
  var command = h.EnvironmentCommand('TESTING')
  h.Compile(command)
  assert_equal([command, 'some value'], h.Output())
enddef

def TestPreservesExistingEnvironment()
  var old = exists('$OTHER') ? $OTHER : null_string
  try
    $OTHER = 'some value'
    h.Setup({environment: {TESTING: 'another value'}})
    var command = h.EnvironmentCommand('OTHER')
    h.Compile(command)
    assert_equal([command, 'some value'], h.Output())
  finally
    if old is null_string
      unlet $OTHER
    else
      $OTHER = old
    endif
  endtry
enddef

def TestClearEnvironment()
  var old = exists('$OTHER') ? $OTHER : null_string
  try
    $OTHER = 'some value'
    h.Setup({
      clear_environment: true,
      environment: {HOME: '/'},
    })
    var command = h.EnvironmentCommand('OTHER')
    h.Compile(command)
    assert_equal([command, h.InvalidEnvironmentValue('OTHER')], h.Output())
  finally
    if old is null_string
      unlet $OTHER
    else
      $OTHER = old
    endif
  endtry
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case('environment passes configured variables to commands', TestSetsEnvironmentVariable),
    h.Case('environment preserves inherited variables', TestPreservesExistingEnvironment),
    h.Case('clear_environment removes inherited variables', TestClearEnvironment),
  ]
enddef

defcompile
