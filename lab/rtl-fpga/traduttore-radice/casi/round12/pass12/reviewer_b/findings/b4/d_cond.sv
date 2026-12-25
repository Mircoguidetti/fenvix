//T d_cond
module d_cond(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
assign y = s ? a/a : b/a; assign z = (a/a == 1) ? b : 8'h55;
endmodule
