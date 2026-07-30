vim9script

import './helpers.vim' as h
import './test_auto_jump.vim' as auto_jump
import './test_auto_scroll.vim' as auto_scroll
import './test_bang_expansion.vim' as bang_expansion
import './test_basic.vim' as basic
import './test_carriage_return.vim' as carriage_return
import './test_compilation_directory.vim' as compilation_directory
import './test_completion.vim' as completion
import './test_default_command.vim' as default_command
import './test_directory_change.vim' as directory_change
import './test_environment.vim' as environment
import './test_error.vim' as error
import './test_hidden_output.vim' as hidden_output
import './test_interrupt.vim' as interrupt
import './test_multi_step_command.vim' as multi_step_command

execute 'set runtimepath^=' .. fnameescape(h.ROOT)
filetype plugin on

var cases: list<dict<any>> = []
for suite in [
  auto_jump.Cases(),
  auto_scroll.Cases(),
  bang_expansion.Cases(),
  basic.Cases(),
  carriage_return.Cases(),
  compilation_directory.Cases(),
  completion.Cases(),
  default_command.Cases(),
  directory_change.Cases(),
  environment.Cases(),
  error.Cases(),
  hidden_output.Cases(),
  interrupt.Cases(),
  multi_step_command.Cases(),
]
  extend(cases, suite)
endfor

assert_equal(46, len(cases), 'the complete port must register 46 tests')

if exists('$COMPILE_MODE_TEST_COMPILE_ONLY') && $COMPILE_MODE_TEST_COMPILE_ONLY ==# '1'
  if !empty(v:errors)
    for message in v:errors
      echomsg message
    endfor
    cquit 1
  endif
  quit
endif

g:compile_mode = h.BaseConfig()
runtime! plugin/compile-mode.vim

for Case in cases
  h.Run(Case.name, Case.Func)
endfor

if !empty(v:errors)
  for message in v:errors
    echomsg message
  endfor
  cquit 1
endif

quit
