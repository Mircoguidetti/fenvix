module xb16_256 #(P=16, W=256) (input clk, input [P-1:0] v, input [P-1:0][$clog2(P)-1:0] dst, input [P-1:0][W-1:0] d, input [P-1:0][W/8-1:0] be, output logic [P-1:0] ov, output logic [P-1:0][W-1:0] od, output logic [P-1:0] stall);
 logic [P-1:0][P-1:0] req, g; logic [P-1:0][$clog2(P)-1:0] ptr;
 always_comb begin req = '0; for (int i = 0; i < P; i++) if (v[i]) req[dst[i]][i] = 1'b1; stall = v; for (int o = 0; o < P; o++) begin logic [2*P-1:0] dbl; logic [P-1:0] rot; dbl = {req[o], req[o]} >> ptr[o]; rot = dbl[P-1:0] & -dbl[P-1:0]; dbl = {rot, rot} << ptr[o]; g[o] = dbl[2*P-1:P]; stall &= ~g[o]; end end
 always_ff @(posedge clk) for (int o = 0; o < P; o++) begin ov[o] <= |g[o]; for (int i = 0; i < P; i++) if (g[o][i]) begin ptr[o] <= i + 1; for (int b = 0; b < W/8; b++) if (be[i][b]) od[o][b*8 +: 8] <= d[i][b*8 +: 8]; end end
endmodule
