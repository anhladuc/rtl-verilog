`timescale 1ns/1ps

module rptr_empty(
  input rd_clk, rd_rst, rd_en,
  input [3:0] rq2_wptr,
  output reg empty,
  output [2:0] rd_addr,
  output reg [3:0] rd_gray
);
  reg [3:0] rd_bin;
  wire [3:0] rd_bin_next, rd_gray_next;
  wire empty_next;

  assign rd_addr = rd_bin[2:0];
  assign rd_bin_next = rd_bin + (rd_en && !empty);
  assign rd_gray_next = (rd_bin_next >> 1) ^ rd_bin_next;
  assign empty_next = (rd_gray_next == rq2_wptr);

  always @(posedge rd_clk or posedge rd_rst) begin
    if (rd_rst) begin
      rd_bin <= 4'b0;
      rd_gray <= 4'b0;
      empty <= 1'b1;
    end else begin
      rd_bin <= rd_bin_next;
      rd_gray <= rd_gray_next;
      empty <= empty_next;
    end
  end
endmodule
