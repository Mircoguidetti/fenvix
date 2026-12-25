module t_be(input clk, input [7:0] a, output logic [7:0] o); integer i; always @* begin o = 0; for (i = 0; i < 8; i = i + 1) if (a[i]) o = i; end endmodule
