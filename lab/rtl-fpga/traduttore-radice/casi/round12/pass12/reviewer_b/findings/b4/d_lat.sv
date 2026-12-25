//T d_lat
module d_lat(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] l; always_latch if (s) l = a; assign y = l/l; assign z = l/8'(l+0);
endmodule
