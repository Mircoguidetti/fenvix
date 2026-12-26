module t_gclk(input clk, input en, input [3:0] a, output logic [3:0] o); logic e; always @(posedge clk) e <= en; wire g = clk & e; always @(posedge g) o <= o + a; endmodule
