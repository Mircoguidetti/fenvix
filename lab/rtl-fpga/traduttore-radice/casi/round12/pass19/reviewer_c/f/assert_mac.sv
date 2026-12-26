`define A(x) assert (x);
module t(input clk, input c, v, output reg [3:0] q);
always_ff @(posedge clk) if (v) `A(c) else q <= q + 1;
endmodule
