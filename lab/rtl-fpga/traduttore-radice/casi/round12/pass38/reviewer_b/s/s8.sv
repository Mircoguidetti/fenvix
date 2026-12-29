module s8(input clk, input rst, input [7:0][31:0] a, input [7:0] v, input [7:0] w, input [7:0][31:0] d, output logic [7:0][31:0] q, output logic [7:0] g);
 logic [31:0] m [8][1024]; // banked memory with crossbar and priority
 logic [7:0] busy; logic [7:0][2:0] who; logic [7:0] en;
 always_comb begin busy = 0; g = 0; who = 0; en = 0; for (int i = 0; i < 8; i++) if (v[i] && !busy[a[i][4:2]]) begin busy[a[i][4:2]] = 1; who[a[i][4:2]] = i; g[i] = 1; en[a[i][4:2]] = 1; end end
 for (genvar b = 0; b < 8; b++) always_ff @(posedge clk) if (en[b]) begin if (w[who[b]]) m[b][a[who[b]][14:5]] <= d[who[b]]; else q[b] <= m[b][a[who[b]][14:5]]; end
endmodule