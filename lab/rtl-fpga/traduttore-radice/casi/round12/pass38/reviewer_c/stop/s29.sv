 module s29(input logic clk, rst_n, input logic [3:0] c, input logic [7:0] a, b, output logic [7:0] q); logic [7:0] x; assign {x[3:0], x[7:4]} = a; assign q = x; endmodule
