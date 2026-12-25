module so_comb_no_input(input clk, input [7:0] a, output logic [7:0] q, y); logic [7:0] x; always_comb x = 8'h42; always @* y = 8'h24; always @(posedge clk) q <= x + y + a; endmodule
