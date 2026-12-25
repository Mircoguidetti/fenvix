`define TP #1
module os_dly_macro(input clk, input [7:0] a, output logic [7:0] q, r); always @(posedge clk) begin q <= `TP a; r <= q; end endmodule
