module kk1_u(input clk, input dbg, input en_n, input [7:0] a, output logic [7:0] y); logic [7:0] r; initial if (dbg) r = 5; else r = 9;
 always_ff @(posedge clk or posedge en_n) if (en_n) y <= 3; else y <= a + r; endmodule
module kk1(input clk, input [7:0] a, output [7:0] y); kk1_u u(clk, 1'b0, 1'b1, a, y); endmodule
