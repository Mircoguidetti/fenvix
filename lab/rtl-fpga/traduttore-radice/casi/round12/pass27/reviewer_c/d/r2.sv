module top(input clk, input [1:0] s, output logic [7:0] y); logic [7:0] t [4]; initial t = '{8'h1x, 8'h2, 8'h3, 8'h4}; always_ff @(posedge clk) y <= t[s]; endmodule
