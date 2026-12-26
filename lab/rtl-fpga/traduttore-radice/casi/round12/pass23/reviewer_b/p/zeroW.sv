module c #(parameter N=0)(input [7:0] a, output [31:0] o); logic [N-1:0] v; assign v=a; assign o={$bits(v),{8'(v)}} ; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] o1; c c1(a,o1); assign y=o1; assign r={24'd2,6'd0,a[1:0]};

endmodule
