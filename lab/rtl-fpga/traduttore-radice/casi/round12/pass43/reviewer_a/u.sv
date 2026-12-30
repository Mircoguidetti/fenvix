interface pif #(parameter W=8); logic v; logic [W-1:0] d; modport s(output v, d); modport m(input v, d); endinterface
module pe(input clk, rst, pif.m li, ui, pif.s ro, bo, input clr, output logic signed [31:0] acc);
 always_ff @(posedge clk or posedge rst) if (rst) begin ro.v<=0; ro.d<=0; bo.v<=0; bo.d<=0; acc<=0; end else begin ro.v<=li.v; ro.d<=li.d; bo.v<=ui.v; bo.d<=ui.d; if (clr) acc<=0; else if (li.v&ui.v) acc <= acc + $signed(li.d)*$signed(ui.d); end endmodule
module u1(input clk, rst, clr, input [31:0][7:0] a, w, input [31:0] va, vw, input [4:0] r, c, output logic signed [31:0] y);
 pif h[33*32](); pif v[33*32](); logic signed [31:0] acc [32][32];
 for (genvar i=0;i<32;i++) begin: e assign h[i*33].v = va[i]; assign h[i*33].d = a[i]; assign v[i].v = vw[i]; assign v[i].d = w[i]; end
 for (genvar i=0;i<32;i++) for (genvar j=0;j<32;j++) begin: g pe p(.clk, .rst, .li(h[i*33+j]), .ro(h[i*33+j+1]), .ui(v[i*32+j]), .bo(v[(i+1)*32+j]), .clr, .acc(acc[i][j])); end
 assign y = acc[r][c]; endmodule
// packed table written and read at moving places in a loop (a multi-port regfile with forwarding)
module u2(input clk, rst, input [3:0] we, input [3:0][6:0] wa, input [3:0][63:0] wd, input [3:0][6:0] ra, output logic [3:0][63:0] rd); logic [127:0][63:0] m, n;
 always_comb begin n = m; for (int p=0;p<4;p++) begin if (we[p]) n[wa[p]] = wd[p]; rd[p] = n[ra[p]]; end end always_ff @(posedge clk) m <= n; endmodule
// histogram: read-modify-write at moving places
module u3(input clk, rst, input [7:0][6:0] b, input [7:0] v, input [6:0] ra, output logic [31:0] y); logic [127:0][31:0] m;
 always_ff @(posedge clk) if (rst) m = '0; else for (int p=0;p<8;p++) if (v[p]) m[b[p]] = m[b[p]] + 1; assign y = m[ra]; endmodule
module u4(input clk, rst, input [15:0][7:0] b, input [15:0] v, input [7:0] ra, output logic [31:0] y); logic [31:0] m [256], n [256];
 always_comb begin n = m; for (int p=0;p<16;p++) if (v[p]) n[b[p]] = n[b[p]] + 1; end always_ff @(posedge clk) if (rst) m <= '{default:0}; else m <= n; assign y = m[ra]; endmodule
// conv line buffer window 5x5 x 64 wide, packed, and max pool
module u5(input clk, en, input [63:0][7:0] px, input [5:0] x, output logic [15:0] s, output logic [7:0] mx); logic [4:0][63:0][7:0] lb; logic [4:0][4:0][7:0] win;
 always_ff @(posedge clk) if (en) begin lb[0] <= px; for (int i=1;i<5;i++) lb[i] <= lb[i-1]; end
 always_comb begin s=0; mx=0; for (int i=0;i<5;i++) for (int j=0;j<5;j++) begin win[i][j] = (int'(x)+j<64) ? lb[i][int'(x)+j] : 8'd0; s = s + 16'(win[i][j]); if (win[i][j]>mx) mx=win[i][j]; end end endmodule
// ring buffer of structs packed, pointers, 64 x 100 bits, with peek of next 4
module u6(input clk, rst, push, pop, input [99:0] d, input [3:0] pe, output logic [3:0][99:0] q, output logic full, empty); logic [63:0][99:0] f; logic [6:0] wp, rp; logic [63:0] vld;
 always_ff @(posedge clk or posedge rst) if (rst) begin wp<=0; rp<=0; f<='0; vld<='0; end else begin if (push&!full) begin f[wp[5:0]] <= d; vld[wp[5:0]]<=1; wp<=wp+1; end if (pop&!empty) begin vld[rp[5:0]]<=0; rp<=rp+1; end for (int i=0;i<4;i++) if (pe[i]) f[6'(rp+i)][0] <= ^d; end
 assign full = wp-rp==64; assign empty = wp==rp; for (genvar i=0;i<4;i++) assign q[i] = vld[6'(rp+i)] ? f[6'(rp+i)] : '0; endmodule
