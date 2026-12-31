//C q03 clk=2
// arbiters of N ports for memory channels in one block: oldest first by comparing ages, K grants a cycle
module q03 #(parameter N = 32, K = 4, A = 8, L = $clog2(N))(input clk, rst_n, input [N-1:0] r, input [N-1:0][1:0] ch, output logic [K-1:0] gv, output logic [K-1:0][L-1:0] gi, output logic [N-1:0] g);
  logic [N-1:0][A-1:0] age; logic [3:0] cu; logic [A-1:0] m;
  always_comb begin g = '0; gv = '0; gi = '0; cu = '0; for (int k = 0; k < K; k++) begin m = '0; for (int i = 0; i < N; i++) if (r[i] && !g[i] && !cu[ch[i]] && (!gv[k] || age[i] > m)) begin gv[k] = 1; gi[k] = L'(i); m = age[i]; end if (gv[k]) begin g[gi[k]] = 1; cu[ch[gi[k]]] = 1; end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) age <= '0; else for (int i = 0; i < N; i++) if (g[i] | ~r[i]) age[i] <= '0; else if (~&age[i]) age[i] <= age[i] + 1;
endmodule
