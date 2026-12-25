module os_vector_edge(input clk, input [7:0] a, output logic [7:0] n); logic [3:0] c = 0; initial n = 0; always @(posedge clk) c <= c + 1; always @(posedge c) n <= n + a; endmodule
