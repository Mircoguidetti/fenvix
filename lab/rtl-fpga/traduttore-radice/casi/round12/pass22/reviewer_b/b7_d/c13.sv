module t(input clk, input [3:0] a, output logic [3:0] y,z); always @* begin y=a; y[0]=z[1]; end always @* begin z=~a; z[2]=y[3]; end endmodule
