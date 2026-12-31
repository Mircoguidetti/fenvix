module s(input a, output logic y); initial y = 1; always @* y = a; endmodule
module t(input clk, input [1:0] a, input b, input [3:0] d, output logic [3:0] q); wire w; s u(.a(a[0]), .y(w)); wire k = ~w; always @(k) q <= q + d; endmodule
