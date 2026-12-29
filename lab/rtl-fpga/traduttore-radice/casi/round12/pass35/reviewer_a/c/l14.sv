module t(input clk, input [7:0] d, output reg [7:0] y); reg [7:0] m [1:8]; always @(posedge clk) begin m[1]<=d; for(int i=2;i<=8;i++) m[i]<=m[i-1]; end assign y=m[8]; endmodule
