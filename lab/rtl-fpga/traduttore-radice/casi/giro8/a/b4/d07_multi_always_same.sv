module d07_multi_always_same(input clk, input [3:0] a, input b, input c, output reg [3:0] q); always @(posedge clk) if (b) q <= a; always @(posedge clk) if (c) q <= ~a;
endmodule
