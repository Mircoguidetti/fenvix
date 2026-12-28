module t(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] w = a & ~a; always @(w) if (a[1]) o = 8'd3; else o = 8'd4; endmodule
