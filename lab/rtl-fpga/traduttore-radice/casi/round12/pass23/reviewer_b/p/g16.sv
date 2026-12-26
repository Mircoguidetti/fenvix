module q #(parameter logic [7:0] A=1, parameter logic [15:0] B=A*A)(output [15:0] o); assign o=B; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
q #(.A(200)) u(y[15:0]); assign y[63:16]=0; assign r=40000;

endmodule
