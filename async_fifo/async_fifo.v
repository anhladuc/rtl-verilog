`timescale 1ns/1ps

module async_fifo(
  input wr_clk, wr_rst, wr_en,
  input [7:0] din,
  output full,
  input rd_clk, rd_rst, rd_en,
  output [7:0] dout,
  output empty
);
  wire [2:0] wr_addr, rd_addr;
  wire [3:0] wr_gray, rd_gray;
  wire [3:0] wq2_rptr, rq2_wptr;

  fifo_mem u_mem(
    .wr_clk(wr_clk),
    .wr_en(wr_en),
    .full(full),
    .wr_addr(wr_addr),
    .rd_addr(rd_addr),
    .din(din),
    .dout(dout)
  );

  // Dong bo con tro doc sang mien ghi va nguoc lai
  sync_2ff u_sync_r2w(
    .clk(wr_clk),
    .rst(wr_rst),
    .d_in(rd_gray),
    .d_out(wq2_rptr)
  );

  sync_2ff u_sync_w2r(
    .clk(rd_clk),
    .rst(rd_rst),
    .d_in(wr_gray),
    .d_out(rq2_wptr)
  );

  wptr_full u_wptr_full(
    .wr_clk(wr_clk),
    .wr_rst(wr_rst),
    .wr_en(wr_en),
    .wq2_rptr(wq2_rptr),
    .full(full),
    .wr_addr(wr_addr),
    .wr_gray(wr_gray)
  );

  rptr_empty u_rptr_empty(
    .rd_clk(rd_clk),
    .rd_rst(rd_rst),
    .rd_en(rd_en),
    .rq2_wptr(rq2_wptr),
    .empty(empty),
    .rd_addr(rd_addr),
    .rd_gray(rd_gray)
  );
endmodule
