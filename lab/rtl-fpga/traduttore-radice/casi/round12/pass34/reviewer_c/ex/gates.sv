module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire [3:0] z; nand g[3:0](z, a, b); xnor x1(w[0], a[0], a[1], b[0]); not n1(w[1], w[2], en); buf (w[3], w[4], w[5], a[2]); assign w[7:6]=0; always @(posedge clk) q <= z;
endmodule
