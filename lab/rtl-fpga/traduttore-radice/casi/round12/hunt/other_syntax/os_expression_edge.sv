module os_expression_edge(input clk, input [7:0] a, output logic [7:0] n); logic [3:0] c = 0; initial n = 0; always @(posedge clk) c <= c + 1; always @(posedge (c[1] & c[0])) n <= n + a; endmodule
