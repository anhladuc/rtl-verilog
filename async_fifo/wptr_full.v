`timescale 1ns/1ps

module wptr_full(
  input wr_clk, wr_rst, wr_en,
  input [3:0] wq2_rptr,
  output reg full,
  output [2:0] wr_addr,
  output reg [3:0] wr_gray
);
  reg [3:0] wr_bin;
  wire [3:0] wr_bin_next, wr_gray_next;
  wire full_next;

  assign wr_addr = wr_bin[2:0];
  assign wr_bin_next = wr_bin + (wr_en && !full);
  assign wr_gray_next = (wr_bin_next >> 1) ^ wr_bin_next;

  // Day khi 2 bit cao dao nhau va 2 bit thap bang nhau
  assign full_next = (wr_gray_next == {~wq2_rptr[3:2], wq2_rptr[1:0]});

  always @(posedge wr_clk or posedge wr_rst) begin
    if (wr_rst) begin
      wr_bin <= 4'b0;
      wr_gray <= 4'b0;
      full <= 1'b0;
    end else begin
      wr_bin <= wr_bin_next;
      wr_gray <= wr_gray_next;
      full <= full_next;
    end
  end
endmodule
