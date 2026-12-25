module a4(input clk, input [3:0] a, output logic [3:0] q, output logic d); initial d = 0; always_ff @(posedge clk) d <= ~d; initial q <= 3; always_ff @(posedge d) q <= q + a; endmodule
