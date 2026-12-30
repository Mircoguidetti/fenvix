module q2000001031(input logic clk, rst, input logic [2:0] p, p2, input logic [7:0] en, input logic [23:0] d, input logic [7:0][2:0] ix, output logic [199:0] y, z, output logic [7:0] co);
  typedef logic [4:0] e_t;
  e_t q [8][5]; logic [2:0] st;
  e_t g [8][5], h [8][5]; logic [7:0] cnt;
  always_comb begin
    for (int i = 0; i < 1; i++) g = q; h = '{default: '0}; cnt = 0; for (int i = 0; i < 8; i++) begin if (en[i]) begin h[((int'(p) + i) % 8)][(p2 > 3 ? ((int'(ix[i]) + i) % 5) : (i % 5))] = 5'(5'(g[(p2 > 2 ? (int'(ix[i]) % 8) : (i % 8))][0]) + 5'd9); g[(i % 8)][(i % 5)][2:2] = (en[i] ? 1'd1 : 1'd0); end else begin h[((int'(p) + i) % 8)][((int'(ix[i]) + i) % 5)] = 5'(5'(d >> i) ^ 5'(d >> (i + 2*i))); end for (int j = 0; j < 8; j++) begin if (g[((int'(ix[i]) * 2 + 4) % 8)][(int'(ix[j]) % 5)] > 5'd27) begin if (i == 3) continue; h[(int'(p[0]) * 3 + (i % 4))][(int'(ix[i]) % 5)] = (en[j] ? 5'd25 : 5'(g[(((int'(st) + i) % 8) == 7 ? 0 : (i % 7))][(int'(p[0]) * 2 + (i % 3))])); end else begin g[(int'(p) % 8)][((int'(p) + j) % 5)] = 5'(5'd16 - 5'd12); end if (j > 0) begin cnt = cnt + 1;  end end h[(int'(p) % 8)][(((int'(p) + i) % 5) == 4 ? 0 : (i % 4))] = 5'(g[((int'(ix[i]) * 3 + 1) % 8)][(((int'(st) + i) % 5) == 4 ? 0 : (int'(ix[i]) % 4))]); end for (int i = 0; i < 8; i++) begin if (en[(i+i) % 8]) begin g[(int'(ix[i]) % 8)][((int'(ix[i]) % 5) == 4 ? 0 : (i % 4))] = 5'(d >> i); g[(p2 > 4 ? (i % 8) : (i % 8))][(int'(p[0]) * 2 + (i % 3))][3:0] = 4'(g[3][(i % 5)][2:2]); end for (int j = 0; j < 8; j++) begin h[((int'(ix[j]) % 8) == 7 ? 0 : (i % 7))][(int'(p) % 5)][3:3] = 1'(g[(int'(p[0]) * 3 + (i % 4))][(j % 5)]); if (!(g[((int'(p) + j) % 8)][(i % 5)] != 5'd0 || en[i])) h = '{default: '0}; end  end
    for (int i = 0; i < 8; i++) for (int j = 0; j < 5; j++) begin y[(i*5+j)*5 +: 5] = g[i][j]; z[(i*5+j)*5 +: 5] = h[i][j]; end
    co = cnt; end
  always_ff @(posedge clk) begin if (rst) q <= '{default: '0}; else q <= g; st <= rst ? 0 : st + p2; end
endmodule
