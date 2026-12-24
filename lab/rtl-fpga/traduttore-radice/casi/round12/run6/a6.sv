module a6(input clk, input [3:0] a, b, input [1:0] c, output logic [3:0] y); logic [3:0] v; always @* begin v[1:0]=a; y = v+b; v = b; end endmodule
