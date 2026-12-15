`timescale 1ns/1ps

module fifo_mem(
  input wr_clk, wr_en, full,
  input [2:0] wr_addr, rd_addr,
  input [7:0] din,
  output [7:0] dout
);
  reg [7:0] mem [0:7];

  // Doc to hop theo dia chi doc hien tai
  assign dout = mem[rd_addr];

  always @(posedge wr_clk) begin
    if (wr_en && !full)
      mem[wr_addr] <= din;
  end
endmodule
