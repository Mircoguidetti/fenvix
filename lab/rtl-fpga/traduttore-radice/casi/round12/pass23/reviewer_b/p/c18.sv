module module_x #(parameter W=1,K=1)(input [W-1:0] a, output [W-1:0] o); assign o=a+K; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [3:0] x); casez(x) 4'b1???: return 3; default: return 1; endcase endfunction module_x #(8,f(9)) u(a,y[7:0]); assign y[63:8]=0; assign r=8'(a+3);

endmodule
