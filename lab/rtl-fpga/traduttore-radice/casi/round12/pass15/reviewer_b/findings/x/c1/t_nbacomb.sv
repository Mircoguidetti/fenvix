module t_nbacomb(input clk, input [7:0] a, output logic [7:0] y, q); logic [7:0] t; always @* begin t <= a; y <= t + 1; end always_ff @(posedge clk) q <= y; endmodule
