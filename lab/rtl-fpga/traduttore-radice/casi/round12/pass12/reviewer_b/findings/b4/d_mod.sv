//T d_mod
module d_mod(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
assign y = a % a; assign z = (a/a) % (b/b);
endmodule
