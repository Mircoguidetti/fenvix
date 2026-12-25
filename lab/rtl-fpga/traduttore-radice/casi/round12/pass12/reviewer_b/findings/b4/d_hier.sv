//T d_hier
module d_hier(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
sub u(a); assign y = u.r / u.r; assign z = u.r/a; endmodule module sub(input [7:0] a); wire [7:0] r = a;
endmodule
