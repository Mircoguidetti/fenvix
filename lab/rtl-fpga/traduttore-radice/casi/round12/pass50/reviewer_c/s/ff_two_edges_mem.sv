
module ff_two_edges_mem (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [8]; always_ff @(posedge clk) if (v) m[a] <= d; always_ff @(negedge clk) y <= m[b];
endmodule
