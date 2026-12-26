//# g
module t(input clk, input signed [7:0] a, output signed [15:0] o, output [15:0] q); reg signed [15:0] acc = 0; reg signed [7:0] z [0:3]; integer i; initial for (i=0;i<4;i=i+1) z[i] = 0; always @(posedge clk) begin z[0] <= a; for (i=1;i<4;i=i+1) z[i] <= z[i-1]; acc <= z[0]*-8'sd3 + z[1]*8'sd7 + ((z[2]*z[3]) >>> 2); end assign o = acc; assign q = acc[15:8] * z[1]; endmodule
