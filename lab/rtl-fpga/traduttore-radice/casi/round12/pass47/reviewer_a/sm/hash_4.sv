module t(input clk, rst, input [3:0] v, input [3:0][31:0] key, output logic [3:0] hit, output logic [3:0][1:0] way);
logic [31:0] tag [4][4], n [4][4]; logic val [4][4], nv [4][4];
always_comb begin for (int s = 0; s < 4; s++) for (int w = 0; w < 4; w++) begin n[s][w] = tag[s][w]; nv[s][w] = val[s][w]; end hit = 0; way = 0;
 for (int p = 0; p < 4; p++) if (v[p]) begin automatic logic [1:0] s = key[p][1:0] ^ key[p][3:2]; for (int w = 0; w < 4; w++) if (nv[s][w] && n[s][w] == key[p]) begin hit[p] = 1; way[p] = 2'(w); end
  if (!hit[p]) for (int w = 0; w < 4; w++) if (!nv[s][w]) begin n[s][w] = key[p]; nv[s][w] = 1; way[p] = 2'(w); break; end end end
always_ff @(posedge clk) for (int s = 0; s < 4; s++) for (int w = 0; w < 4; w++) begin tag[s][w] <= n[s][w]; val[s][w] <= rst ? 1'b0 : nv[s][w]; end
endmodule
