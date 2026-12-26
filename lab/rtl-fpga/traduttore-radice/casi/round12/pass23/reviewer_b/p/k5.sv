module m(input [7:0] a, output [7:0] o); parameter P=2; localparam Q=P*3; assign o=a*Q; endmodule module w1(input [7:0] a, output [7:0] o); parameter K=5; m x(a,o); defparam x.P=K+1; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] p,q; w1 u(a,p); w1 v(a,q); defparam v.K=9; assign y={p,q}; assign r={8'(a*18),8'(a*30)};

endmodule
