module s2(input x, c, output logic [7:0] q); always @(x or posedge c) q = 5; endmodule
module s5(input x, c, output logic [7:0] q); always @(x or c) q = 5; endmodule
module t210(input clk, a, output logic [7:0] q); wire w0 = a & ~a; s2 u(.x(w0), .c(clk), .q(q)); endmodule
module t211(input clk, a, output logic [7:0] q); wire w0 = a & ~a; s5 u(.x(w0), .c(w0), .q(q)); endmodule
module t212(input clk, a, output logic [7:0] q); wire w0 = a & ~a; always @(w0) q = 5; endmodule
module t213(input clk, a, output logic [7:0] q); wire w0 = a & ~a; s2 u(.x(w0), .c(w0), .q(q)); endmodule
