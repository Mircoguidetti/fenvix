module t(input clk, input [3:0] d, output reg [3:0] q, output [3:0] y); reg [3:0] m [0:3]; initial begin m[0]=1; m[1]=2; m[2]=3; m[3]=4; end
 always @(posedge clk) begin q <= m[d[1:0]]; if (d[3]) m[d[1:0]] <= d; end assign y = m[1]; endmodule
