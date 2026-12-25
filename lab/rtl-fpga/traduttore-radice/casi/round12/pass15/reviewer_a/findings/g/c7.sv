module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); logic [7:0] x; always_latch begin if (f) x=a; if (p[0]) x[3:0]=d[3:0]; end assign o=x; endmodule
