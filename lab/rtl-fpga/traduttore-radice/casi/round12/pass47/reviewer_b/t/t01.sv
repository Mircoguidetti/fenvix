// wavefront allocator N x N, diagonal by diagonal, with rotating priority diagonal
module t01 #(parameter N = 32) (input logic clk, rst, input logic [N-1:0][N-1:0] req, output logic [N-1:0][N-1:0] gnt); logic [$clog2(N)-1:0] pd;
  always_comb begin logic [N-1:0] rf, cf; rf = '1; cf = '1; gnt = '0;
    for (int d = 0; d < N; d++) for (int r = 0; r < N; r++) begin automatic int c = (d + int'(pd) + N - r) % N; if (req[r][c] && rf[r] && cf[c]) begin gnt[r][c] = 1; rf[r] = 0; cf[c] = 0; end end end
  always_ff @(posedge clk) if (rst) pd <= '0; else pd <= pd + 1'b1;
endmodule
