`define PICK(a) a
module core_top(input wire clk, output reg [7:0] q); initial q = 0; always @(posedge clk) q <= q + `PICK(`ifdef FAST 1 `else 2 `endif); endmodule
