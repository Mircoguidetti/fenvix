module cell_1500(input clk, input [7:0] i, d, output [7:0] o, output reg [7:0] q);
 integer k; wire [7:0] t = i ^ d; assign o = (t << 1) + i; always @(posedge clk) for (k=0;k<8;k=k+1) q[k] <= o[7-k];
endmodule
module ch1500(input clk, input [7:0] a, output [7:0] y); wire [7:0] c [0:1500]; wire [7:0] q [0:1500]; assign c[0] = a; assign q[0] = 0;
 genvar g; generate for (g=0; g<1500; g=g+1) begin : l wire [7:0] ci, co, qq; assign ci = c[g]; assign c[g+1] = co; assign q[g+1] = qq; cell_1500 u(.clk(clk), .i(ci), .d(q[g]), .o(co), .q(qq)); end endgenerate assign y = q[1500]; endmodule
