module a5(input clk, input [3:0] a, b, input [1:0] c, output logic [3:0] y); logic [3:0] v[4]; always @* begin v[0]=a; y = v[c]; for (int i=0;i<4;i++) v[i] = a + b + i; end endmodule
