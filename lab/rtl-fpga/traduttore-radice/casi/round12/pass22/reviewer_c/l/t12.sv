module t12(input clk, input [7:0] a, output logic [7:0] y); always @* begin y = a; if (a[0]) y[a[2:0]] = 0; end endmodule
