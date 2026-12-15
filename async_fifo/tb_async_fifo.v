`timescale 1ns/1ps

module tb_async_fifo;
  reg wr_clk, wr_rst, wr_en;
  reg [7:0] din;
  wire full;

  reg rd_clk, rd_rst, rd_en;
  wire [7:0] dout;
  wire empty;

  integer i, j;

  async_fifo u_async_fifo(
    .wr_clk(wr_clk), .wr_rst(wr_rst), .wr_en(wr_en), .din(din), .full(full),
    .rd_clk(rd_clk), .rd_rst(rd_rst), .rd_en(rd_en), .dout(dout), .empty(empty)
  );

  // wr_clk = 100 MHz (10 ns), rd_clk ~ 37 MHz (27 ns)
  initial wr_clk = 0;
  always #5 wr_clk = ~wr_clk;

  initial rd_clk = 0;
  always #13.5 rd_clk = ~rd_clk;

  initial begin
    $monitor("t=%0t wr=%b din=%h wgray=%b full=%b | rd=%b dout=%h rgray=%b empty=%b",
             $time, wr_en, din, u_async_fifo.wr_gray, full,
             rd_en, dout, u_async_fifo.rd_gray, empty);
    $dumpfile("async_fifo.vcd");
    $dumpvars(0, tb_async_fifo);

    // Pha 1: reset hai mien xung nhip
    wr_rst = 1; rd_rst = 1;
    wr_en = 0; rd_en = 0;
    din = 8'h00;
    #30;
    @(negedge wr_clk) wr_rst = 0;
    @(negedge rd_clk) rd_rst = 0;
    repeat (2) @(posedge wr_clk);

    // Pha 2: ghi 8 gia tri (A0..A7) cho toi khi day
    for (i = 0; i < 8; i = i + 1) begin
      @(negedge wr_clk);
      wr_en = 1;
      din = 8'hA0 + i;
      @(posedge wr_clk);
    end
    @(negedge wr_clk) wr_en = 0;

    // Ghi thua 3 lan luc FIFO dang day (phai bi chan)
    for (i = 0; i < 3; i = i + 1) begin
      @(negedge wr_clk);
      wr_en = 1;
      din = 8'hEE;
      @(posedge wr_clk);
    end
    @(negedge wr_clk) wr_en = 0;

    // Cho con tro ghi dong bo qua 2 tang FF sang mien doc
    repeat (4) @(posedge rd_clk);

    // Pha 3: doc het 8 gia tri o mien rd_clk cham
    for (i = 0; i < 8; i = i + 1) begin
      @(negedge rd_clk);
      rd_en = 1;
      @(posedge rd_clk);
    end
    @(negedge rd_clk) rd_en = 0;

    // Doc thua 2 lan luc FIFO dang rong
    for (i = 0; i < 2; i = i + 1) begin
      @(negedge rd_clk);
      rd_en = 1;
      @(posedge rd_clk);
    end
    @(negedge rd_clk) rd_en = 0;
    repeat (4) @(posedge wr_clk);

    // Pha 4: ghi va doc song song 12 byte (10..1B) giua 2 mien xung nhip
    fork
      begin
        for (i = 0; i < 12; i = i + 1) begin
          @(negedge wr_clk);
          while (full) begin
            wr_en = 0;
            @(negedge wr_clk);
          end
          wr_en = 1;
          din = 8'h10 + i;
          @(posedge wr_clk);
        end
        @(negedge wr_clk) wr_en = 0;
      end

      begin
        j = 0;
        while (j < 12) begin
          @(negedge rd_clk);
          if (!empty) begin
            rd_en = 1;
            j = j + 1;
          end else begin
            rd_en = 0;
          end
          @(posedge rd_clk);
        end
        @(negedge rd_clk) rd_en = 0;
      end
    join

    #40;
    $finish;
  end
endmodule
