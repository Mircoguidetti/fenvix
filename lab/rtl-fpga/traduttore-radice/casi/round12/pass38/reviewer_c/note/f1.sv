module f1(input logic clk, input logic [3:0] c, d, output logic [3:0] q); logic en; always_ff @(posedge clk) en <= c[0]; always_ff @(posedge clk iff en) q <= d; endmodule
