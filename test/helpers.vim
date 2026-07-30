vim9script

export const ROOT = fnamemodify(expand('<sfile>:p'), ':h:h')
export const BUFFER_NAME = '*compilation*'

export def Case(name: string, Fn: any): dict<any>
  return {name: name, Func: Fn}
enddef

export def BaseConfig(extra: dict<any> = {}): dict<any>
  var config: dict<any> = {
    ask_about_save: false,
    ask_to_interrupt: false,
    buffer_name: BUFFER_NAME,
    error_locus_highlight: false,
  }
  extend(config, extra, 'force')
  return config
enddef

export def Setup(config: dict<any> = {})
  execute 'silent! %bwipeout!'
  execute 'cd ' .. fnameescape(ROOT)
  setqflist([], 'r')
  g:compile_mode = BaseConfig(config)
  unlet! g:compile_command
  unlet! g:compilation_buffer
  unlet! g:compilation_directory
  unlet! g:compilation_exit_code
  unlet! g:compile_mode_test_event
  execute 'augroup CompileModeTest'
  autocmd!
  augroup END
enddef

export def Run(name: string, Fn: any)
  Setup()
  if exists(':Compile') != 2
    add(v:errors, $'{name}: missing :Compile (expected in tests-only phase)')
    return
  endif

  try
    call(Fn, [])
  catch
    add(v:errors, $'{name}: {v:exception} @ {v:throwpoint}')
  finally
    execute 'augroup CompileModeTest'
    autocmd!
    augroup END
  endtry
enddef

def WatchEvent(pattern: string)
  g:compile_mode_test_event = ''
  execute 'augroup CompileModeTest'
  autocmd!
  execute $'autocmd User {pattern} g:compile_mode_test_event = expand("<amatch>")'
  augroup END
enddef

def WaitForEvent(pattern: string)
  var started = reltime()
  while get(g:, 'compile_mode_test_event', '') !=# pattern
    if reltimefloat(reltime(started)) >= 5.0
      assert_report($'timed out waiting for User {pattern}')
      return
    endif
    sleep 10m
  endwhile
enddef

export def Compile(command: string = '', should_wait: bool = true)
  WatchEvent('CompilationFinished')
  if empty(command)
    execute 'silent Compile'
  else
    execute 'silent Compile ' .. command
  endif
  if should_wait
    WaitForEvent('CompilationFinished')
  endif
enddef

export def Recompile()
  WatchEvent('CompilationFinished')
  execute 'silent Recompile'
  WaitForEvent('CompilationFinished')
enddef

export def WaitForCompilation()
  WaitForEvent('CompilationFinished')
enddef

export def Interrupt()
  WatchEvent('CompilationInterrupted')
  execute 'silent CompileInterrupt'
  WaitForEvent('CompilationInterrupted')
enddef

export def Wait(milliseconds: number)
  sleep milliseconds .. 'm'
enddef

export def CompilationBufnr(): number
  return bufnr(get(g:compile_mode, 'buffer_name', BUFFER_NAME))
enddef

export def Output(finished: bool = true): list<string>
  var lines = getbufline(CompilationBufnr(), 1, '$')
  if len(lines) < 4
    return []
  endif
  var end_index = len(lines) - (finished ? 3 : 2)
  return end_index >= 3 ? lines[3 : end_index] : []
enddef

export def AllOutput(): list<string>
  return getbufline(CompilationBufnr(), 1, '$')
enddef

export def QuoteForEcho(text: string): string
  return has('win32') ? text : shellescape(text)
enddef

export def PrintCommand(text: string): string
  return 'echo ' .. QuoteForEcho(text)
enddef

export def CompileError(error_text: string)
  Compile('echo ' .. QuoteForEcho(error_text))
enddef

export def CompileErrors(error_texts: list<string>)
  var quoted = mapnew(error_texts, (_, value) => shellescape(value))
  var formats = repeat(['%s'], len(error_texts))
  Compile($'printf ''{join(formats, "\\n")}'' {join(quoted, " ")}')
enddef

export def SunAdaError(filename: string, row: number, col: number): string
  return $'{filename}, line {row}, char {col}:'
enddef

export def MavenError(filename: string, row: number, col: number): string
  return $'{filename}:[{row},{col}] '
enddef

export def TypeScriptError(filename: string, row: number, col: number): string
  return $'{filename}({row},{col}): error TS22: '
enddef

export def AssertAtLocus(filename: string, row: number, col: number)
  assert_equal(filename, expand('%:t'))
  assert_equal(row, line('.'))
  assert_equal(col, col('.'))
enddef

export def AssertCursorAtError(error_text: string)
  var lines = getbufline(CompilationBufnr(), 1, '$')
  var expected_line = index(lines, error_text) + 1
  assert_true(expected_line > 0, $'error not present in compilation buffer: {error_text}')
  assert_equal(expected_line, line('.'))
enddef

export def AssertQuickfixError(filename: string, row: number, col: number, text: string)
  execute 'silent QuickfixErrors'
  var found = false
  for item in getqflist()
    if item.text ==# text
      found = true
      assert_equal(filename, fnamemodify(bufname(item.bufnr), ':t'))
      assert_equal(row, item.lnum)
      assert_equal(col, item.col)
      break
    endif
  endfor
  assert_true(found, $'quickfix entry not found: {text}')
enddef

export def MultiStepCommand(first: string, second: string, seconds: number): string
  if has('win32')
    return $'echo {first}&& ping 127.0.0.1 -n {seconds + 1} > nul && echo {second}'
  elseif &shell =~# '\%(pwsh\|powershell\)$'
    return $'Write-Output ''{first}''; Start-Sleep -Seconds {seconds}; Write-Output ''{second}'''
  endif
  return $'echo ''{first}'' && sleep {seconds} && echo ''{second}'''
enddef

export def PwdCommand(): string
  if has('win32')
    return 'echo %cd%'
  elseif &shell =~# '\%(pwsh\|powershell\)$'
    return '$pwd'
  endif
  return 'pwd'
enddef

export def EnvironmentCommand(name: string): string
  if has('win32')
    return $'echo %{name}%'
  elseif &shell =~# '\%(pwsh\|powershell\)$'
    return $'echo $Env:{name}'
  endif
  return $'echo ${name}'
enddef

export def InvalidEnvironmentValue(name: string): string
  return has('win32') ? $'%{name}%' : ''
enddef

defcompile
