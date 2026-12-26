module t_latck(input clk, input [7:0] a, output logic [7:0] o); wire [3:0] k = 4'hc; always_latch if (k[3 +: 2] == 1) o = a; else if (a[0]) o = ~a; endmodule
