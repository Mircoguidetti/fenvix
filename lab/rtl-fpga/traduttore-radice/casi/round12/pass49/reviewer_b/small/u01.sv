//T t
// permute with modulo of N lanes (N not a power of 2)
module t(input clk, input [6-1:0][15:0] d, input [$clog2(6)-1:0] r, output logic [6-1:0][15:0] q);
 localparam N = 6; always_ff @(posedge clk) for (int i = 0; i < N; i++) q[i] <= d[(i + r) % N]; endmodule
