`timescale 1ns/1ps

// 2-Flip-Flop synchronizer: read Gray pointer -> write clock domain
module sync_r2w #(
    parameter ADDR_WIDTH = 3
) (
    input  wire                wclk,
    input  wire                wrst_n,
    input  wire [ADDR_WIDTH:0] rptr,
    output reg  [ADDR_WIDTH:0] wq2_rptr
);
    reg [ADDR_WIDTH:0] wq1_rptr;

    always @(posedge wclk or negedge wrst_n) begin
        if (!wrst_n) begin
            {wq2_rptr, wq1_rptr} <= {(2*(ADDR_WIDTH+1)){1'b0}};
        end else begin
            {wq2_rptr, wq1_rptr} <= {wq1_rptr, rptr};
        end
    end
endmodule
