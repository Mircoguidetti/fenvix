module plru #(parameter S=64, N=SIZE, L=$clog2(N))(input logic clk, rst_n, acc, input logic [$clog2(S)-1:0] set, input logic [L-1:0] way, output logic [L-1:0] vic);
  logic [N-2:0] tr [S]; logic [N-2:0] c, u;
  always_comb begin int n; c = tr[set]; n = 0; for (int l = 0; l < L; l++) begin vic[L-1-l] = c[n]; n = 2*n + 1 + c[n]; end u = c; n = 0; for (int l = 0; l < L; l++) begin u[n] = ~way[L-1-l]; n = 2*n + 1 + way[L-1-l]; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) foreach (tr[i]) tr[i] <= '0; else if (acc) tr[set] <= u;
endmodule
