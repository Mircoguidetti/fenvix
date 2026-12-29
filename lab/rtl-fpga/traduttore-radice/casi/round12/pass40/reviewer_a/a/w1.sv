module w1(input logic clk, input longint a, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = v[(a - 1) +: 4]; endmodule
module w2(input logic clk, input int a, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = v[(a - 1) +: 4]; endmodule
module w3(input logic clk, input longint a, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = v[(a - 2) +: 4]; endmodule
module w4(input logic clk, input logic [39:0] a, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = v[(a - 40'd1) +: 4]; endmodule
module w5(input logic clk, input logic [39:0] a, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = v[(a - 40'd2) +: 4]; endmodule
module w6(input logic clk, input longint a, input logic signed [2:0] b, input logic [31:0] d, output logic y); logic [0:31] v; always_ff @(posedge clk) v<=d; assign y = v[31 - a]; endmodule
module w7(input logic clk, input longint a, input logic signed [2:0] b, input logic [31:0] d, output logic y); logic [0:31] v; always_ff @(posedge clk) v<=d; assign y = v[30 - (a+b)]; endmodule
module w8(input logic clk, input longint a, input logic signed [2:0] b, input logic [31:0] d, output logic y); logic [0:31] v; always_ff @(posedge clk) v<=d; assign y = v[31 - (a+b)]; endmodule
