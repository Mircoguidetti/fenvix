module s(input clk, output logic [3:0] q);  always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output logic [3:0] y); s u(clk, y); initial u.q = 5;  endmodule
