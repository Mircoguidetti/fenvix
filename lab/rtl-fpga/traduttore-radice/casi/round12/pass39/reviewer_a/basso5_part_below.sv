module o1(input logic clk, input logic signed [2:0] a, input logic [3:0] d, output logic [1:0] y); logic [5:2] v; always_ff @(posedge clk) v<=d; assign y = !(a > 0) ? v[a + 2 -: 2] : 2'd0; endmodule
module o2(input logic clk, input logic signed [2:0] a, input logic [3:0] d, output logic [1:0] y); logic [5:2] v; always_ff @(posedge clk) v<=d; assign y = v[a + 2 -: 2]; endmodule
module o3(input logic clk, input logic signed [19:0] a, input logic [3:0] d, output logic [1:0] y); logic [2:5] v; always_ff @(posedge clk) v<=d; assign y = v[a - 5 -: 2]; endmodule
module o4(input logic clk, input logic [2:0] a, input logic [3:0] d, output logic [1:0] y); logic [5:2] v; always_ff @(posedge clk) v<=d; assign y = v[a -: 2]; endmodule
module o5(input logic clk, input logic [2:0] a, input logic [3:0] d, output logic [1:0] y); logic [3:0] v; always_ff @(posedge clk) v<=d; assign y = v[a -: 2]; endmodule
module o6(input logic clk, input logic [2:0] a, input logic [3:0] d, output logic [1:0] y); logic [4:1] v; always_ff @(posedge clk) v<=d; assign y = v[a + 1 -: 2]; endmodule
