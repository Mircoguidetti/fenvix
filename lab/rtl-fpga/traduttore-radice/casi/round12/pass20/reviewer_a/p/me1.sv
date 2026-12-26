interface I; logic [7:0] x; modport m(input .p(x[3:0])); endinterface module u(I.m i, output [31:0] y); assign y = i.p; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
I i(); assign i.x = a; u n(i, o); assign e = a[3:0];
endmodule
