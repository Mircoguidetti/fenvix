module t(input clk, input [3:0] a, output reg [3:0] q);
genvar i; generate for (i=0;i<4;i++) begin : g wire x = a[i]; always @(posedge clk) q[i] <= $rose(x); end endgenerate
endmodule
