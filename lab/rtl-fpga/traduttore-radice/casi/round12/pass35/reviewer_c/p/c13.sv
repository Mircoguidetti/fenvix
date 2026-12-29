module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] c; always @(posedge clk) c <= c + 1; wire tc = c == 4'hf; always @(posedge tc) y <= y + 1; endmodule
