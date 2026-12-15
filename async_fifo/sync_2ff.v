`timescale 1ns/1ps

// Bo dong bo 2 tang FF cho con tro Gray 4-bit
module sync_2ff(
  input clk, rst,
  input [3:0] d_in,
  output reg [3:0] d_out
);
  reg [3:0] q1;

  always @(posedge clk or posedge rst) begin
    if (rst) begin
      q1 <= 4'b0;
      d_out <= 4'b0;
    end else begin
      q1 <= d_in;
      d_out <= q1;
    end
  end
endmodule
