module t(input clk, input [3:0] x, output [3:0] z); reg [3:0] m; integer i; always @(posedge clk) for (i=0;i<4;i=i+1) m[i] <= x[3-i]; assign z = m;  endmodule
