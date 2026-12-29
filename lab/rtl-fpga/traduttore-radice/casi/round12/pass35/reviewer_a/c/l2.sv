module t(input clk, input [32:1] v, output reg [32:1] q); always @(posedge clk) for(int i=0;i<4;i++) q[i*8+1+:8]<=v[(3-i)*8+1+:8]; endmodule
