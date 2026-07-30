vim9script

import './helpers.vim' as h

def TestHidesConfiguredOutput()
  h.Setup({hidden_output: '^hello.*'})
  h.Compile("printf '%s\\n%s' hello goodbye")
  assert_equal(-1, index(h.AllOutput(), 'hello'))
  assert_true(index(h.AllOutput(), 'goodbye') >= 0)
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case('hidden_output removes matching output', TestHidesConfiguredOutput),
  ]
enddef

defcompile
