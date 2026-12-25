`define STR(x) `"x`"
module r1c(input clk, output reg q); always @(posedge clk) q <= 1;  localparam NAME = `STR(core0); endmodule
