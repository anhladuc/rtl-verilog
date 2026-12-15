# rtl-verilog

Kho lưu trữ code thiết kế RTL (Verilog / SystemVerilog) và testbench mô phỏng bằng Icarus Verilog.

## Cấu trúc thư mục

- `eda_play/combinational_logic/`: Các mạch tổ hợp cơ bản (Logic Gates, Encoder/Decoder, MUX/DEMUX, Comparator, Half/Full Adder, Subtractor).
- `eda_play/mach_tuan_tu/`: Các mạch tuần tự (Flip-Flop RS/JK/D/T, Counter 4-bit, Synchronous FIFO `FIFO_8bit.sv`).
- `async_fifo/`: Thiết kế Asynchronous FIFO (`fifo_mem.v`, `sync_2ff.v`, `wptr_full.v`, `rptr_empty.v`, `async_fifo.v`, `tb_async_fifo.v`).

## Mô phỏng Asynchronous FIFO

```bash
iverilog -o async_fifo.vvp async_fifo/*.v
vvp async_fifo.vvp
```
