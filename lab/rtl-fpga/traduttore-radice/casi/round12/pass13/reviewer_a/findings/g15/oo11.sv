module oo11_u(input clk, input [7:0] iv, a, output logic [7:0] y); initial y = iv; always @(posedge clk) y <= y + a; endmodule
module oo11(input clk, input [7:0] a, output [7:0] y); oo11_u u(clk, 8'h42, a, y); endmodule
