module ss1_u(input clk, input [7:0] a, output logic [7:0] y); wire v = 1; wire w = v; logic [7:0] pc; initial pc = w ? 8'h10 : 0; always @(posedge clk) pc <= pc + a; assign y = pc; endmodule
module ss1_v(input clk, input [7:0] a, input [31:0] m, n, input [2:0] s, output logic [31:0] pc); always @(posedge clk) pc <= (~{31'd0, m != n}) >> s; endmodule
module ss1(input clk, input [7:0] a, input [31:0] m, n, input [2:0] s, output [7:0] y, output [31:0] z); ss1_u u(clk, a, y); ss1_v v(clk, a, m, n, s, z); endmodule
