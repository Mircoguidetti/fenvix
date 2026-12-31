module t #(N=8)(input logic clk, rst, en, input logic [N-1:0] v, input logic [N-1:0][3:0] key, input logic [15:0] add [N], output logic [23:0] hist [16], output logic [3:0] mode_, output logic [N-1:0] cf);
 // histogram with several updates on the same place in one tick, and conflict detection
 logic [23:0] h [16]; always_ff @(posedge clk) if (rst) for (int i = 0; i < 16; i++) h[i] = 0; else if (en) for (int i = 0; i < N; i++) if (v[i]) h[key[i]] = h[key[i]] + 24'(add[i]);
 always_comb begin hist = h; mode_ = 0; for (int i = 1; i < 16; i++) if (h[i] > h[mode_]) mode_ = 4'(i); cf = '0; for (int i = 0; i < N; i++) for (int j = 0; j < i; j++) begin if (!v[i]) break; if (v[j] && key[i] == key[j]) begin cf[i] = 1; break; end end end
endmodule
