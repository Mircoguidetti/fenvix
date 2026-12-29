module s(input clk, output logic [7:0] q); parameter P = 3; localparam Q = P*2; always_ff @(posedge clk) q <= q + Q; endmodule
module t(input clk, output [7:0] q, r); s a(clk, q); s b(clk, r); defparam b.P = 7; endmodule
