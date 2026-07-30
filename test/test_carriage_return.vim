vim9script

import './helpers.vim' as h

const ECHOED = 'hello world'

def TestTrailingCarriageReturn()
  var command = "printf 'hello world\\r\\n'"
  h.Compile(command)
  assert_equal([command, ECHOED], h.Output())
enddef

def TestMultipleTrailingCarriageReturns()
  var command = "printf 'hello world\\r\\r\\r\\n'"
  h.Compile(command)
  assert_equal([command, ECHOED], h.Output())
enddef

def TestCarriageReturnClearsLine()
  var command = "printf 'Hello, world!\\rhello world\\n'"
  h.Compile(command)
  assert_equal([command, ECHOED], h.Output())
enddef

def TestCarriageReturnWithEscapeSequence()
  var command = "printf 'Hello, world!\\r\\e[Khello world\\n'"
  h.Compile(command)
  assert_equal([command, "\x1b[K" .. ECHOED], h.Output())
enddef

export def Cases(): list<dict<any>>
  return [
    h.Case('a trailing carriage return has no visible effect', TestTrailingCarriageReturn),
    h.Case('multiple trailing carriage returns have no visible effect', TestMultipleTrailingCarriageReturns),
    h.Case('a carriage return clears to the start of the line', TestCarriageReturnClearsLine),
    h.Case('carriage returns preserve following escape sequences', TestCarriageReturnWithEscapeSequence),
  ]
enddef

defcompile
