module t(input clk, input [64:1] d, input [6:0] s, input [6:0] r, output reg [512-1:0] q);
integer i; always @(posedge clk) for(i=0;i<512;i=i+1) q[i] <= d[(s^i[6:0])+r]; endmodule