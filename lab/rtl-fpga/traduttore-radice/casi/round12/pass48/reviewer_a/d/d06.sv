module t #(N=4, W=8)(input logic clk, rst_n, input logic [N-1:0] push, pop, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, output logic [N-1:0] e, f, output logic [N-1:0][4:0] c);
 // shared memory with linked lists: N queues in 16 places
 logic [W-1:0] m [16]; logic [3:0] nx [16]; logic [3:0] hd [N], tl [N]; logic [15:0] used; logic [4:0] cn [N];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin used = 0; for (int i = 0; i < N; i++) begin hd[i] = 0; tl[i] = 0; cn[i] = 0; end for (int i = 0; i < 16; i++) begin m[i] = 0; nx[i] = 0; end end else begin
  for (int i = 0; i < N; i++) begin if (pop[i] && cn[i] != 0) begin used[hd[i]] = 0; hd[i] = nx[hd[i]]; cn[i] = cn[i] - 1; end
   if (push[i]) for (int j = 0; j < 16; j++) begin if (used[j]) continue; used[j] = 1; m[j] = d[i]; if (cn[i] == 0) hd[i] = j[3:0]; else nx[tl[i]] = j[3:0]; tl[i] = 4'(j); cn[i]++; break; end end end
 always_comb for (int i = 0; i < N; i++) begin q[i] = m[hd[i]]; e[i] = cn[i] == 0; f[i] = &used; c[i] = cn[i]; end
endmodule
