module t(input clk, input [8:1] d, input [3:0] s, input [3:0] r, output reg [15:0] q);
integer i; always @(posedge clk) for(i=0;i<16;i=i+1) q[i] <= d[(s^i[3:0])+r]; endmodule
