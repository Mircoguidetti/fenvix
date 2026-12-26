module c(a,b,y); input signed [3:0] a; input [3:0] b; output [7:0] y; reg signed [7:0] y; always @(a or b) y=a*$signed(b); endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [15:0] o; c u(.a(a[3:0]),.b(b[3:0]),.y(o[7:0])); assign o[15:8]=0; assign y=o; wire signed [7:0] m={{4{a[3]}},a[3:0]},n={{4{b[3]}},b[3:0]}; wire [7:0] q=m*n; assign r=q;

endmodule
