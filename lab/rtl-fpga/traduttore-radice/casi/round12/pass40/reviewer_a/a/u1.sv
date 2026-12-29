module u1(input logic clk, input logic signed [3:0] m, input logic [31:0] d, output logic [3:0] y); logic [0:31] v; always_ff @(posedge clk) v <= d; assign y = v[m +: 4]; endmodule
module u2(input logic clk, input logic signed [4:0] m, input logic [31:0] d, output logic [3:0] y); logic [0:31] v; always_ff @(posedge clk) v <= d; assign y = v[m +: 4]; endmodule
module u3(input logic clk, input logic signed [7:0] m, input logic [31:0] d, output logic [3:0] y); logic [0:31] v; always_ff @(posedge clk) v <= d; assign y = v[m +: 4]; endmodule
module u4(input logic clk, input logic signed [3:0] m, input logic [31:0] d, output logic y); logic [0:31] v; always_ff @(posedge clk) v <= d; assign y = v[m]; endmodule
module u5(input logic clk, input logic signed [3:0] m, input logic [7:0] d, output logic [1:0] y); logic [0:7] v; always_ff @(posedge clk) v <= d; assign y = v[m +: 2]; endmodule
module u6(input logic clk, input logic signed [3:0] m, input logic [15:0] d, output logic [1:0] y); logic [0:15] v; always_ff @(posedge clk) v <= d; assign y = v[m +: 2]; endmodule
