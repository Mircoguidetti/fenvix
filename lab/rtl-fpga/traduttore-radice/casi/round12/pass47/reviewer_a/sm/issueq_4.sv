module t(input clk, rst, input [3:0] dv, input [3:0][6:0] s0, s1, dd, input [7:0] wv, input [7:0][6:0] wt, output logic [3:0] iv, output logic [3:0][6:0] itag, output logic full);
typedef struct packed {logic v, r0, r1; logic [6:0] t0, t1, d;} e_t; e_t q [4], n [4]; logic [1:0] age [4]; logic taken [4]; logic [2:0] used;
always_comb begin for (int i = 0; i < 4; i++) begin n[i] = q[i]; taken[i] = 0; end iv = 0; itag = 0; used = 0;
 for (int i = 0; i < 4; i++) for (int w = 0; w < 8; w++) if (wv[w]) begin if (n[i].t0 == wt[w]) n[i].r0 = 1; if (n[i].t1 == wt[w]) n[i].r1 = 1; end
 for (int p = 0; p < 4; p++) for (int i = 0; i < 4; i++) if (q[i].v && q[i].r0 && q[i].r1 && !taken[i]) begin iv[p] = 1; itag[p] = q[i].d; taken[i] = 1; n[i].v = 0; break; end
 for (int p = 0; p < 4; p++) if (dv[p]) for (int i = 0; i < 4; i++) if (!n[i].v) begin n[i] = '{1'b1, 1'b0, 1'b0, s0[p], s1[p], dd[p]}; break; end
 for (int i = 0; i < 4; i++) used += 3'(q[i].v); full = used > 4 - 4; end
always_ff @(posedge clk) for (int i = 0; i < 4; i++) q[i] <= rst ? '0 : n[i];
endmodule
