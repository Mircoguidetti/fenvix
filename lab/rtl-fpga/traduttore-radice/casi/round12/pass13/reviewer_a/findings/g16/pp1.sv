module pp1_u(input clk, input rst, input [7:0] d, output logic [7:0] q); always @(posedge clk or posedge rst) if (rst) q <= 8'h11; else q <= q + d; endmodule
module pp1(input clk, input [7:0] a, output [7:0] y, z); wire nc; pp1_u u(clk, nc, a, y); pp1_u v(clk, , a, z); endmodule
