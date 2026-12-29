module t(input clk, input [31:0] v, output reg [31:0] q); always @(posedge clk) for(int i=1;i<=4;i++) q[(i-1)*8+:8]<=v[(4-i)*8+:8]; endmodule
