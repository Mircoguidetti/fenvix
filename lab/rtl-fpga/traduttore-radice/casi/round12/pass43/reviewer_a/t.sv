module t1(input clk, rst, en, input [63:0][7:0] a, w, input [5:0] r, c, output logic [31:0] y); typedef struct packed {logic v; logic [7:0] h, u; logic [31:0] s;} pe_t; pe_t [63:0][63:0] p;
 always_ff @(posedge clk or negedge rst) if (!rst) p <= '0; else if (en) for (int i=0;i<64;i++) for (int j=0;j<64;j++) begin
  if (j==0) begin p[i][j].h <= a[i]; p[i][j].v <= 1; end else begin p[i][j].h <= p[i][j-1].h; p[i][j].v <= p[i][j-1].v; end
  if (i==0) p[i][j].u <= w[j]; else p[i][j].u <= p[i-1][j].u; if (p[i][j].v) p[i][j].s <= p[i][j].s + p[i][j].h * p[i][j].u; end
 assign y = p[r][c].s; endmodule
module t2(input clk, rst, en, clr, input [31:0][7:0] a, w, input [4:0] r, c, output logic [31:0] y); typedef struct packed {logic v; logic [7:0] h, u; logic [31:0] s;} pe_t; pe_t q[32][32], d[32][32];
 always_comb begin d = q; for (int i=0;i<32;i++) for (int j=0;j<32;j++) begin d[i][j].h = j==0 ? a[i] : q[i][j-1].h; if (i==0) d[i][j].u = w[j]; else d[i][j].u = q[i-1][j].u; if (en) begin d[i][j].v = 1; d[i][j].s = d[i][j].s + d[i][j].h*d[i][j].u; if (clr) d[i][j].s = 0; end end end
 always_ff @(posedge clk) if (rst) q <= '{default:'0}; else q <= d; assign y = q[r][c].s; endmodule
module t3(input clk, rst, input [7:0] we, input [7:0][7:0] wa, input [7:0][63:0] wd, input [7:0] ra, output [63:0] y); logic [255:0][63:0] m;
 always_ff @(posedge clk) if (rst) m <= '0; else for (int p=0;p<8;p++) if (we[p]) m[wa[p]] <= wd[p]; assign y = m[ra]; endmodule
module t4(input clk, input we, input [63:0] strb, input [5:0] wa, input [511:0] wd, input [5:0] ra, output [511:0] y); logic [63:0][63:0][7:0] m;
 always_ff @(posedge clk) if (we) for (int b=0;b<64;b++) if (strb[b]) m[wa][b] <= wd[8*b+:8]; assign y = m[ra]; endmodule
module t5(input [31:0] req, input [31:0][4:0] dst, input [31:0][127:0] d, output logic [31:0][127:0] q, output logic [31:0] v);
 always_comb begin q='0; v='0; for (int o=0;o<32;o++) for (int i=0;i<32;i++) if (req[i] && dst[i]==o) begin q[o] = d[i]; v[o]=1; end end endmodule
module t6(input clk, input [127:0][31:0] d, output logic [127:0][31:0] q); logic [127:0][31:0] v; logic [31:0] t;
 always_comb begin v = d; for (int s=0;s<16;s++) for (int i=s%2;i+1<128;i+=2) if (v[i] > v[i+1]) begin t = v[i]; v[i] = v[i+1]; v[i+1] = t; end end always_ff @(posedge clk) q <= v; endmodule
module t7(input clk, input [255:0][15:0] d, output logic [31:0] q); logic [511:0][31:0] t; 
 always_comb begin t='0; for (int i=0;i<256;i++) t[256+i] = 32'(signed'(d[i])); for (int i=255;i>0;i--) t[i] = t[2*i]+t[2*i+1]; end always_ff @(posedge clk) q <= t[1]; endmodule
module t8(input clk, en, input [63:0] d, input [6:0] r, output logic [63:0] y); logic [127:0][63:0] b;
 always_ff @(posedge clk) if (en) begin b <= {b[126:0], d}; end assign y = b[r]; endmodule
module t9(input clk, input [1023:0][7:0] d, input [9:0] s, output logic [1023:0][7:0] q); always_ff @(posedge clk) for (int i=0;i<1024;i++) q[i] <= d[10'(i+s)]; endmodule
module t10(input clk, input [63:0][7:0] d, input [5:0] s, output logic [63:0][7:0] q); always_ff @(posedge clk) for (int i=0;i<64;i++) q[i] <= d[6'(i+s)]; endmodule
module t11(input clk, input [4095:0] d, output logic [12:0] q); logic [12:0] c; always_comb begin c=0; for (int i=0;i<4096;i++) c = c + 13'(d[i]); end always_ff @(posedge clk) q <= c; endmodule
module t12(input clk, input [4095:0] d, output logic [12:0] q); always_comb begin q='1; for (int i=4095;i>=0;i--) if (d[i]) q = 13'(i); end endmodule
