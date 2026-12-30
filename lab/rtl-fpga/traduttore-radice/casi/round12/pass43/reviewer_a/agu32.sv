module hu32(input clk, rst, input [2:0] mode, input [31:0][7:0] a, w, input [31:0] en, input [5:0] r, c, output logic [31:0] y); typedef struct packed {logic v; logic [7:0] h, u; logic [31:0] s;} pe_t; pe_t q [32][32], n [32][32];
 function automatic logic [31:0] mac(input logic [31:0] s, input signed [7:0] x, y, input sat); logic signed [32:0] t; t = $signed(s) + x*y; if (sat && t[32]!=t[31]) return t[32] ? 32'h80000000 : 32'h7fffffff; return t[31:0]; endfunction
 always_comb begin n = q; for (int i=0;i<32;i++) for (int j=0;j<32;j++) begin if (!en[i]) continue; n[i][j].h = j==0 ? a[i] : q[i][(j+31)%32].h; n[i][j].v = q[i][j].v;
  case (mode) 0: begin n[i][j].u = i==0 ? w[j] : q[(i+31)%32][j].u; n[i][j].s = mac(q[i][j].s, n[i][j].h, n[i][j].u, 1); end 1: begin n[i][j].s = i==0 ? '0 : q[(i+31)%32][j].s; n[i][j].s = n[i][j].s + n[i][j].h; end 2: n[i][j] = q[i][(j+1)%32]; default: if (n[i][j].v) begin n[i][j].s = 0; n[i][j].v = 0; end endcase
  if (mode[2] && n[i][j].s[31]) n[i][j].s = 0; end end
 always_ff @(posedge clk) if (rst) q <= '{default:'0}; else q <= n; assign y = q[r][c].s; endmodule
