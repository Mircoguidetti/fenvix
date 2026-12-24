module d06_multi_always_pieces(input clk, input [3:0] a, input b, output reg [7:0] q); always @(posedge clk) q[3:0] <= a; always @(posedge clk) if (b) q[7:4] <= q[3:0] ^ a;
endmodule
