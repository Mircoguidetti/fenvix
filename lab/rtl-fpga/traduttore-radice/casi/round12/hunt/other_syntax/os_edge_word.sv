module os_edge_word(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; always @(edge clk) n <= n + a; endmodule
