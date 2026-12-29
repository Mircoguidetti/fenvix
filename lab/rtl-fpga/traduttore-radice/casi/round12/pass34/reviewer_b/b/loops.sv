module t(input logic clk, input logic [15:0] a, output logic [4:0] lz, output logic [15:0] srt, output logic [3:0] f, output logic [7:0] g);
 always_comb begin lz = 16; for (int i=15, k=0; i>=0; i--, k++) if (a[i]) begin lz = 5'(k); break; end end
 always_comb begin : sort logic [3:0] v [4]; v = '{a[15:12],a[11:8],a[7:4],a[3:0]}; for (int i=0;i<4;i++) for (int j=0;j<3-i;j++) if (v[j] > v[j+1]) begin automatic logic [3:0] tt = v[j]; v[j] = v[j+1]; v[j+1] = tt; end srt = {v[0],v[1],v[2],v[3]}; end
 always_ff @(posedge clk) begin : blk int n; n = 0; f <= 0; do begin if (a[n +: 2] == 2'b11) begin f <= n[3:0]; disable blk; end n += 3; end while (n < 13); f <= 4'hf; end
 always_comb begin g = 0; for (int i=0; i<16; i+=2) begin if (a[i]) continue; g[i/2] = a[i+1]; end end
endmodule
