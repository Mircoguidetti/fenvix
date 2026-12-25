module kk4_u(input clk, input rst, input [7:0] boot, input [7:0] a, output logic [7:0] y); logic [7:0] pc; initial pc = boot;
 always_ff @(posedge clk or posedge rst) if (rst) y <= 0; else y <= pc; always_ff @(posedge clk) pc <= pc + a; endmodule
module kk4(input clk, input rst, input [7:0] a, output [7:0] y, z); kk4_u u(clk, rst, 8'h40, a, y); kk4_u v(clk, 1'b1, 8'h80, a, z); endmodule
