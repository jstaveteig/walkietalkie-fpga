# Regfile
## Name

Jacob Staveteig

## Description of Design

The regfile contains 32 32-bit registers with two read ports and one write port.

Each 32-bit register is built from 32 instances of the `dffe_ref` module using a generate loop.

The write register is selected using a 5-to-32 one-hot decoder. The decoded write signal is ANDed with `ctrl_writeEnable` to generate the enable signal for each register.

Register 0 is hardwired to zero so that it reads as 0 no matter what.

The two read ports each use their own 5-to-32 decoder. Each register is connected to the corresponding read bus through a tristate buffer, with the decoder controlling which register drives the bus.

## Bugs

No none bugs
