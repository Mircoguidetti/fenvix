interface I; logic [3:0] d; logic [3:0] e; modport m(input d, output e); endinterface
module c(I.m x); assign x.e = x.d + 1; endmodule
module t(input clk, input [3:0] a, output logic [3:0] y); I i(); c u(i); assign i.d = a; always @(posedge clk) y <= i.e; endmodule
