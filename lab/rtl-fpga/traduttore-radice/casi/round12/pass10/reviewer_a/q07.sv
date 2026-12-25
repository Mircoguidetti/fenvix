module q07(input clk, rst, input [7:0] x, output reg [7:0] y); reg [7:0] p [0:3]; integer i;
 initial begin for (i=0;i<4;i=i+1) p[i] = i*3; y = 8'h11; end
 always @(posedge clk) begin : blk reg [7:0] t; t = x; for (i=0;i<4;i=i+1) begin p[i] <= t ^ p[(i+1)%4]; t = t + p[i]; end y <= #1 t; if (rst) disable blk; y <= p[x[1:0]]; end endmodule