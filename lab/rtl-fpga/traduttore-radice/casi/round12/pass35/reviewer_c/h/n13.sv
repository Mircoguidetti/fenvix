module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] c; always @(posedge clk iff a[0]) c <= c + 1; always @(posedge clk) if (a[1]) y <= c; else if (a[2]) y[a[3]] <= 1; endmodule
