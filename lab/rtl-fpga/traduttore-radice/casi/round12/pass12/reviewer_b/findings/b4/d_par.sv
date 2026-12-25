//T d_par
module d_par(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
wire [7:0] w = a; wire [7:0] v = w + 0; assign y = a/v; assign z = (a & 8'hff)/(a | 8'h00);
endmodule
