module os_initial_wait_edges(input clk, input [7:0] a, output logic [7:0] n); initial begin n = 0; repeat (3) @(posedge clk); n = a; end endmodule
