module t(input clk, input [0:31] v, output reg [0:31] q); always @(posedge clk) for(int i=0;i<4;i++) q[i*8+:8]<=v[(3-i)*8+:8]; endmodule
