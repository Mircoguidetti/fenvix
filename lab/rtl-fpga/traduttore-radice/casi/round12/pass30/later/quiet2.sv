module a1(input clk, input a, input [3:0] d, output [3:0] o); wire w3 = (a & !a); logic [3:0] q2; always @(w3 or w4) q2 = q2 + 1; wire w4 = 0; assign o = q2; endmodule
module a2(input clk, input a, input [3:0] d, output [3:0] o); wire w3 = (a & !a); logic [3:0] q2; always @(w3 or a) q2 = q2 + 1; assign o = q2; endmodule
module a3(input clk, input a, input [3:0] d, output [3:0] o); wire w3 = (a & !a); logic [3:0] q2; always @(w3) q2 = d; assign o = q2; endmodule
module a4(input clk, input a, input [3:0] d, output [3:0] o); wire w3 = (a & !a); logic [3:0] q2; always @(posedge w3) q2 = q2 + 1; assign o = q2; endmodule
module a5(input clk, input a, input [3:0] d, output [3:0] o); wire w3 = (a | !a); logic [3:0] q2; always @(w3) q2 = q2 + 1; assign o = q2; endmodule
module a6(input clk, input a, input [3:0] d, output [3:0] o); localparam P = 3; wire [3:0] w3 = P; logic [3:0] q2; always @(w3) q2 = q2 + 1; assign o = q2; endmodule
module a7(input clk, input a, input [3:0] d, output [3:0] o); wire w3 = (a & !a); logic [3:0] q2; always @(edge w3) q2 <= q2 + 1; assign o = q2; endmodule
module a8(input clk, input a, input [3:0] d, output [3:0] o); wire w3 = (a & !a); logic [3:0] q2; always @(w3) q2 <= q2 + 1; assign o = q2; endmodule
module a9(input clk, input a, input [3:0] d, output [3:0] o); wire w3 = (a & !a); logic [3:0] q2; always @(posedge clk or w3) q2 <= q2 + 1; assign o = q2; endmodule
module b1(input clk, input a, input [3:0] d, output [3:0] o); logic w3; initial w3 = 0; logic [3:0] q2; always @(w3) q2 = q2 + 1; assign o = q2; endmodule
