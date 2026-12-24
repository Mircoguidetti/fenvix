module div_index_regs(input clk, input rst_n, input [7:0] x, input [7:0] a, output reg [7:0] y);
 reg [7:0] t [0:3]; integer i;
 always @(posedge clk or negedge rst_n) if (!rst_n) for (i=0;i<4;i=i+1) t[i] <= i; else begin t[0] <= a; t[1] <= t[0]; t[2]<=t[1]; t[3]<=t[2]; end
 always @(posedge clk) y <= t[x / 10];
endmodule
