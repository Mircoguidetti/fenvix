// permute with modulo of N lanes (N not a power of 2)
module t(input clk, input [@N-1:0][15:0] d, input [$clog2(@N)-1:0] r, output logic [@N-1:0][15:0] q);
 localparam N = @N; always_ff @(posedge clk) for (int i = 0; i < N; i++) q[i] <= d[(i + r) % N]; endmodule
