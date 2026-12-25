//C clk=2
module c736000001(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [127:0] o, output logic [7:0] q, p, w);
  logic [3:0][7:0][3:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) if (b[2]) begin m[1*2+c%2][w[2:0]] <= 4'(q); end
  always @(posedge dv) begin q <= q ^ 8'(a) + a; if (e) p <= p + 8*1 + q; end
  always @(posedge clk) if (b[2]) begin m[0*2+c%2][q[2:0]] <= 4'(a+b); m[0*2+c%2][3'(c+d)] <= 4'(b); end
  always_comb begin w = b; for (int i=0;i<8;i++) if (a[i]) w = w + 8'(m[c[1:0]][i]); end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[2][4] , m[2][5] , m[2][6] , m[2][7] , m[3][0] , m[3][1] , m[3][2] , m[3][3] , m[3][4] , m[3][5] , m[3][6] , m[3][7]};
endmodule

//C clk=2 rn
module c736000002(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [15:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0][0:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<2;k++) for (int j=0;j<4;j++) m[1*2+k][j] <= 0; end else if (a[3]) begin m[1*2+c%2][d[1:0]] <= 1'(q); if (b[0]) m[1*2+c%2][c[1:0]] <= 1'(~a); else m[1*2+c%2][c[1:0]] <= 1'(~a); end
  always_comb begin w = b; for (int i=0;i<4;i++) if (a[i]) w = w + 8'(m[d[1:0]][i]); end
  always @(posedge clk) begin q <= 8'(m[c[1:0]][2'(c+d)]) + a;  end
  always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<2;k++) for (int j=0;j<4;j++) m[0*2+k][j] <= 0; end else if (1) begin m[0*2+c%2][d[1:0]] <= 1'(a); end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2
module c736000004(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [127:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk) if (1) begin if (e) m[g][w[1:0]] <= 8'(a^q); else m[g][w[1:0]] <= 8'({8{e}}); m[g][c[1:0]] <= 8'(~a); end
  end
  always_comb begin w = '0; for (int i=0;i<16;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/4][i%4]); end end
  always @(posedge clk) begin q <= q ^ 8'(w) + a; if (e) p <= p + 8*1 + q; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2
module c736000006(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [127:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(q+8'(k)); else f = f(k-1) + 8'(q+8'(k)); endfunction
  assign w = 8'(m[1][a[1:0]]) ^ b;
  for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk) if (a[g%8]) begin m[g][w[1:0]] <= 8'(a); if (b[0]) m[g][d[1:0]] <= 8'({8{e}}); else m[g][d[1:0]] <= 8'(w); end
  end
  always @(posedge clk) begin q <= q + 8'(a) + a; for (int i=0;i<8;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2
module c736000008(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0] m [4]; logic dv; always @(posedge clk) dv <= ~dv;
    always_comb begin w = '0; for (int i=0;i<16;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/4][i%4]); end end
  for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk) if (e) begin m[g][q[1:0]] <= 4'(a+b); end
  end
  always @(posedge clk) begin q <= q + 8'(m[d[1:0]][w[1:0]]) + a;  end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2
module c736000010(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [31:0] o, output logic [7:0] q, p, w);
  logic [3:0] m [4][2]; logic dv; always @(posedge clk) dv <= ~dv;
    assign w = 8'(m[1][q[0:0]]) ^ b;
  always @(posedge clk) if (a[3]) begin m[d[1:0]][c[0:0]] = 4'(~a); end
  always @(posedge clk) begin q <= q ^ 8'(m[1][1]) + a; for (int i=0;i<8;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  assign o = {m[0][0] , m[0][1] , m[1][0] , m[1][1] , m[2][0] , m[2][1] , m[3][0] , m[3][1]};
endmodule

//C clk=2
module c736000011(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [15:0] o, output logic [7:0] q, p, w);
  logic [0:0] m [2][8]; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) if (b[2]) begin m[0*1+c%1][w[2:0]] <= 1'(a); m[0*1+c%1][w[2:0]] <= m[0*1+c%1][w[2:0]] ^ 1'({8{e}}); end
  always @(posedge clk) if (1) begin if (b[0]) m[1*1+c%1][c[2:0]] <= 1'(b&{8{c[0]}}); else m[1*1+c%1][c[2:0]] <= 1'(q); end
  always_comb begin w = '0; for (int i=0;i<16;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/8][i%8]); end end
  always @(posedge clk) begin q <= q ^ 8'(w) + a; if (e) p <= p + 8*1 + q; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7]};
endmodule

//C clk=2
module c736000012(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [15:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0][0:0] m; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(m[k[1:0]][0]); else f = f(k-1) + 8'(m[k[1:0]][0]); endfunction
  always @(posedge clk) if (e) begin m[1*2+c%2][q[1:0]] = m[1*2+c%2][q[1:0]] ^ 1'(~a); m[1*2+c%2][w[1:0]] = 1'(b); end
  always @(posedge clk) if (1) begin m[0*2+c%2][q[1:0]] = 1'({8{e}}); end
  always @(posedge clk) begin q <= q + 8'(m[d[1:0]][w[1:0]]) + a; if (e) p <= p + 8*1 + q; end
  always_comb begin w = '0; for (int i=0;i<16;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/4][i%4]); end end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2
module c736000013(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [255:0] o, output logic [7:0] q, p, w);
  logic [3:0][7:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(m[k[1:0]][0]); else f = f(k-1) ^ 8'(m[k[1:0]][0]); endfunction
  assign w = 8'(m[2][q[2:0]]) ^ b;
  for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk) if (b[2]) begin if (a[1]) m[g][d[2:0]] <= 8'({8{e}}); else m[g][d[2:0]] <= 8'(~a); m[g][d[2:0]] <= 8'(a+b); end
  end
  always @(posedge clk) begin q <= q ^ 8'(w) + a; if (e) p <= p + 8*1 + q; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[2][4] , m[2][5] , m[2][6] , m[2][7] , m[3][0] , m[3][1] , m[3][2] , m[3][3] , m[3][4] , m[3][5] , m[3][6] , m[3][7]};
endmodule

//C clk=2
module c736000014(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [127:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) if (b[2]) begin m[1*2+c%2][2'(c+d)] <= 8'({8{e}}); end
  always_comb begin w = '0; for (int i=0;i<16;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/4][i%4]); end end
  always @(posedge clk) begin q <= q + 8'(m[1][0]) + a; for (int i=0;i<8;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  always @(posedge clk) if (b[2]) begin m[0*2+c%2][q[1:0]] <= 8'(w); m[0*2+c%2][2'(c+d)] <= 8'(a^q); end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2 rn
module c736000016(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [3:0] m [2][8]; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(m[k[0:0]][0]); else f = f(k-1) + 8'(m[k[0:0]][0]); endfunction
  always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<2;k++) for (int j=0;j<8;j++) m[k][j] <= 0; end else if (1) begin m[c[0:0]][c[2:0]] <= m[c[0:0]][c[2:0]] & 4'(~a); m[c[0:0]][d[2:0]] <= 4'({8{e}}); end
  always @(posedge clk) begin q <= 8'(w) + a; for (int i=0;i<3;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  always_comb begin w = '0; for (int i=0;i<16;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/8][i%8]); end end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7]};
endmodule

//C clk=2
module c736000017(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [3:0][1:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(w^8'(k)); else f = f(k-1) ^ 8'(w^8'(k)); endfunction
  for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk) if (1) begin m[g][c[0:0]] = 8'(a^q); end
  end
  assign w = 8'(m[0][a[0:0]]) ^ b;
  always @(posedge clk) begin q <= 8'(a) + a; if (e) p <= p + 8*1 + q; end
  assign o = {m[0][0] , m[0][1] , m[1][0] , m[1][1] , m[2][0] , m[2][1] , m[3][0] , m[3][1]};
endmodule

//C clk=2 rn
module c736000018(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [15:0] o, output logic [7:0] q, p, w);
  logic [3:0][1:0][1:0] m; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(m[k[1:0]][0]); else f = f(k-1) + 8'(m[k[1:0]][0]); endfunction
  for (genvar g=0; g<2; g++) begin : l
    always @(negedge clk or negedge rn) if (!rn) begin for (int k=0;k<4;k++) m[k][g] <= 0; end else if (1) begin m[d[1:0]][g] <= 2'(a+b); end
  end
  always @(posedge clk) begin q <= q + 8'(a) + a; p <= 8 * 1 ^ 8'(a); end
  always_comb begin w = '0; for (int i=0;i<8;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/2][i%2]); end end
  assign o = {m[0][0] , m[0][1] , m[1][0] , m[1][1] , m[2][0] , m[2][1] , m[3][0] , m[3][1]};
endmodule

//C clk=2 rn
module c736000021(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [31:0] o, output logic [7:0] q, p, w);
  logic [3:0] m [2][4]; logic dv; always @(posedge clk) dv <= ~dv;
    for (genvar g=0; g<2; g++) begin : l
    always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<4;k++) m[g][k] <= '0; end else if (e) begin m[g][2'(c+d)][0] <= a[0]; end
  end
  always @(posedge clk) begin q <= q + 8'(m[d[0:0]][w[1:0]]) + a; for (int i=0;i<8;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  always_comb begin w = '0; for (int i=0;i<8;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/4][i%4]); end end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3]};
endmodule

//C clk=2 rn
module c736000023(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [127:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<2;k++) for (int j=0;j<4;j++) m[1*2+k][j] <= 0; end else if (a[3]) begin m[1*2+c%2][2'(c+d)] <= 8'(a); if (b[0]) m[1*2+c%2][q[1:0]] <= 8'(b&{8{c[0]}}); else m[1*2+c%2][q[1:0]] <= 8'(a^q); end
  always @(posedge clk) begin q <= 8'(w) + a; p <= 8 * 1 ^ 8'(w); end
  always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<2;k++) for (int j=0;j<4;j++) m[0*2+k][j] <= 0; end else if (b[2]) begin m[0*2+c%2][w[1:0]] <= 8'(b); m[0*2+c%2][c[1:0]][5] <= ^b; end
  assign w = 8'(m[2][q[1:0]]) ^ b;
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2
module c736000024(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [3:0] o, output logic [7:0] q, p, w);
  logic [1:0][1:0][0:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(negedge clk) begin q <= 8'(m[c[0:0]][c[0:0]]) + a; p <= 8 * 1 ^ 8'(m[d[0:0]][1'(c+d)]); end
  always @(posedge clk) if (1) begin if (q[0]) m[0*1+c%1][c[0:0]] = 1'(a); else m[0*1+c%1][c[0:0]] = 1'(~a); end
  always @(posedge clk) if (e) begin m[1*1+c%1][1'(c+d)] = 1'(~a); end
  assign w = 8'(m[0][1'(c+d)]) ^ b;
  assign o = {m[0][0] , m[0][1] , m[1][0] , m[1][1]};
endmodule

//C clk=2 rn
module c736000025(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [7:0] o, output logic [7:0] q, p, w);
  logic [1:0][1:0][1:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    for (genvar g=0; g<2; g++) begin : l
    always @(negedge clk or negedge rn) if (!rn) begin for (int k=0;k<2;k++) m[k][g] <= 0; end else if (e) begin m[c[0:0]][g] <= 2'(q); end
  end
  always @(negedge clk) begin q <= q ^ 8'(a) + a; if (e) p <= p + 8*1 + q; end
  assign w = 8'(m[0][q[0:0]]) ^ b;
  assign o = {m[0][0] , m[0][1] , m[1][0] , m[1][1]};
endmodule

//C clk=2
module c736000029(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [15:0] o, output logic [7:0] q, p, w);
  logic [1:0][3:0][1:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    for (genvar g=0; g<2; g++) begin : l
    always @(posedge clk) if (e) begin m[g][w[1:0]] <= m[g][w[1:0]] & 2'(w); end
  end
  always @(posedge clk) begin q <= 8'(w) + a; for (int i=0;i<3;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  always_comb begin w = b; for (int i=0;i<4;i++) if (a[i]) w = w + 8'(m[d[0:0]][i]); end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3]};
endmodule

//C clk=2
module c736000030(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [7:0] o, output logic [7:0] q, p, w);
  logic [1:0][3:0][0:0] m; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(m[k[0:0]][0]); else f = f(k-1) ^ 8'(m[k[0:0]][0]); endfunction
  always_comb begin w = b; for (int i=0;i<4;i++) if (a[i]) w = w + 8'(m[d[0:0]][i]); end
  for (genvar g=0; g<2; g++) begin : l
    always @(posedge clk) if (e) begin m[g][q[1:0]] <= 1'(a); end
  end
  always @(posedge clk) begin q <= q ^ 8'(a) + a; for (int i=0;i<8;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3]};
endmodule

//C clk=2
module c736000032(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [31:0] o, output logic [7:0] q, p, w);
  logic [1:0][1:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) begin q <= q ^ 8'(m[1][1]) + a; p <= 8 * 1 ^ 8'(a); end
  always @(posedge clk) if (1) begin m[d[0:0]][w[0:0]] <= 8'({8{e}}); end
  always_comb begin w = b; for (int i=0;i<2;i++) if (a[i]) w = w + 8'(m[c[0:0]][i]); end
  assign o = {m[0][0] , m[0][1] , m[1][0] , m[1][1]};
endmodule

//C clk=2
module c736000034(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [127:0] o, output logic [7:0] q, p, w);
  logic [3:0][7:0] m [4]; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(q+8'(k)); else f = f(k-1) ^ 8'(q+8'(k)); endfunction
  assign w = 8'(m[1][2'(c+d)]) ^ b;
  always @(posedge clk) begin q <= q ^ 8'(m[c[1:0]][2'(c+d)]) + a; if (e) p <= p + 8*1 + q; end
  for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk) if (a[g%8]) begin m[d[1:0]][g] <= 8'(b&{8{c[0]}}); end
  end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2 rn
module c736000035(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [31:0] o, output logic [7:0] q, p, w);
  logic [0:0] m [4][8]; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(w^8'(k)); else f = f(k-1) ^ 8'(w^8'(k)); endfunction
  always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<4;k++) for (int j=0;j<8;j++) m[k][j] <= 0; end else if (a[3]) begin m[c[1:0]][c[2:0]] <= m[c[1:0]][c[2:0]] ^ 1'(a^q); end
  always @(posedge dv) begin q <= 8'(m[2][0]) + a;  end
  always_comb begin w = '0; for (int i=0;i<32;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/8][i%8]); end end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[2][4] , m[2][5] , m[2][6] , m[2][7] , m[3][0] , m[3][1] , m[3][2] , m[3][3] , m[3][4] , m[3][5] , m[3][6] , m[3][7]};
endmodule

//C clk=2 rn
module c736000036(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [3:0][1:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) begin q <= q + 8'(m[3][1]) + a;  end
  always_comb begin w = b; for (int i=0;i<2;i++) if (a[i]) w = w + 8'(m[c[1:0]][i]); end
  for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk or negedge rn) if (!rn) begin m[g] <= '0; end else if (a[g%8]) begin m[g][d[0:0]] <= 8'(a^q); end
  end
  assign o = {m[0][0] , m[0][1] , m[1][0] , m[1][1] , m[2][0] , m[2][1] , m[3][0] , m[3][1]};
endmodule

//C clk=2 rn
module c736000037(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [1:0][7:0][3:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(negedge clk) begin q <= q ^ 8'(m[0][4]) + a;  end
  always @(posedge dv or negedge rn) if (!rn) begin for (int k=0;k<1;k++) for (int j=0;j<8;j++) m[0*1+k][j] = 0; end else if (b[2]) begin m[0*1+c%1][3'(c+d)][1] = a[0]; m[0*1+c%1][d[2:0]][1] = ^b; end
  always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<1;k++) for (int j=0;j<8;j++) m[1*1+k][j] = 0; end else if (a[3]) begin if (q[0]) m[1*1+c%1][w[2:0]] = 4'(q); else m[1*1+c%1][w[2:0]] = 4'(a); m[1*1+c%1][3'(c+d)] = m[1*1+c%1][3'(c+d)] ^ 4'(~a); end
  assign w = 8'(m[0][c[2:0]]) ^ b;
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7]};
endmodule

//C clk=2
module c736000038(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [255:0] o, output logic [7:0] q, p, w);
  logic [3:0][7:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always_comb begin w = '0; for (int i=0;i<32;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/8][i%8]); end end
  always @(posedge clk) begin q <= 8'(w) + a;  end
  always @(posedge clk) if (a[3]) begin if (b[0]) m[d[1:0]][w[2:0]] <= 8'(w); else m[d[1:0]][w[2:0]] <= 8'(b&{8{c[0]}}); m[d[1:0]][c[2:0]][3] <= ^b; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[2][4] , m[2][5] , m[2][6] , m[2][7] , m[3][0] , m[3][1] , m[3][2] , m[3][3] , m[3][4] , m[3][5] , m[3][6] , m[3][7]};
endmodule

//C clk=2
module c736000039(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0][3:0] m; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(m[k[1:0]][0]); else f = f(k-1) + 8'(m[k[1:0]][0]); endfunction
  always @(posedge clk) begin q <= 8'(a) + a; for (int i=0;i<8;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  assign w = 8'(m[1][d[1:0]]) ^ b;
  always @(posedge clk) if (1) begin m[c[1:0]][c[1:0]][0] = e; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2
module c736000040(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [31:0] o, output logic [7:0] q, p, w);
  logic [1:0][7:0][1:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) if (a[3]) begin m[d[0:0]][d[2:0]] <= 2'({8{e}}); end
  always @(posedge clk) begin q <= q + 8'(a) + a;  end
  assign w = 8'(m[0][d[2:0]]) ^ b;
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7]};
endmodule

//C clk=2
module c736000042(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [31:0] o, output logic [7:0] q, p, w);
  logic [1:0][1:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(m[k[0:0]][0]); else f = f(k-1) + 8'(m[k[0:0]][0]); endfunction
  always @(posedge clk) begin q <= q + 8'(m[c[0:0]][q[0:0]]) + a; p <= 8 * 1 ^ 8'(a); end
  always_comb begin w = '0; for (int i=0;i<4;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/2][i%2]); end end
  for (genvar g=0; g<2; g++) begin : l
    always @(posedge clk) if (e) begin m[g][q[0:0]] <= 8'(~a); end
  end
  assign o = {m[0][0] , m[0][1] , m[1][0] , m[1][1]};
endmodule

//C clk=2 rn
module c736000043(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [3:0][7:0] m [2]; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) begin q <= 8'(m[c[0:0]][d[1:0]]) + a; if (e) p <= p + 8*1 + q; end
  always_comb begin w = b; for (int i=0;i<4;i++) if (a[i]) w = w + 8'(m[c[0:0]][i]); end
  always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<2;k++) for (int j=0;j<4;j++) m[k][j] <= 0; end else if (1) begin if (a[1]) m[c[0:0]][d[1:0]] <= 8'(b&{8{c[0]}}); else m[c[0:0]][d[1:0]] <= 8'(b&{8{c[0]}}); m[d[0:0]][2'(c+d)] <= 8'(b&{8{c[0]}}); end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3]};
endmodule

//C clk=2 rn
module c736000045(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [7:0][3:0] m [2]; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<1;k++) for (int j=0;j<8;j++) m[1*1+k][j] = 0; end else if (b[2]) begin m[1*1+c%1][w[2:0]] = 4'(b); end
  always @(posedge clk) begin q <= 8'(m[1][3]) + a; if (e) p <= p + 8*1 + q; end
  always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<1;k++) for (int j=0;j<8;j++) m[0*1+k][j] = 0; end else if (b[2]) begin m[0*1+c%1][w[2:0]] = 4'(~a); end
  always_comb begin w = b; for (int i=0;i<8;i++) if (a[i]) w = w + 8'(m[c[0:0]][i]); end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7]};
endmodule

//C clk=2
module c736000046(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [31:0] o, output logic [7:0] q, p, w);
  logic [1:0][1:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(w^8'(k)); else f = f(k-1) ^ 8'(w^8'(k)); endfunction
  always_comb begin w = b; for (int i=0;i<2;i++) if (a[i]) w = w + 8'(m[c[0:0]][i]); end
  always @(posedge clk) if (e) begin m[1*1+c%1][q[0:0]][1] <= ^b; m[1*1+c%1][w[0:0]] <= 8'(w); end
  always @(posedge clk) begin q <= q ^ 8'(w) + a; p <= 8 * 1 ^ 8'(m[0][1]); end
  always @(posedge clk) if (a[3]) begin m[0*1+c%1][w[0:0]][0] <= e; m[0*1+c%1][1'(c+d)] <= m[0*1+c%1][1'(c+d)] | 8'(~a); end
  assign o = {m[0][0] , m[0][1] , m[1][0] , m[1][1]};
endmodule

//C clk=2
module c736000047(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [7:0] o, output logic [7:0] q, p, w);
  logic [1:0][3:0][0:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) if (e) begin m[0*1+c%1][d[1:0]] <= 1'(a+b); m[0*1+c%1][q[1:0]] <= 1'(q); end
  assign w = 8'(m[1][d[1:0]]) ^ b;
  always @(posedge clk) if (b[2]) begin if (a[1]) m[1*1+c%1][d[1:0]] <= 1'(~a); else m[1*1+c%1][d[1:0]] <= 1'(b&{8{c[0]}}); end
  always @(posedge clk) begin q <= q + 8'(a) + a; for (int i=0;i<3;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3]};
endmodule

//C clk=2
module c736000049(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [127:0] o, output logic [7:0] q, p, w);
  logic [7:0] m [4][4]; logic dv; always @(posedge clk) dv <= ~dv;
    for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk) if (e) begin m[g][2'(c+d)] <= 8'(b&{8{c[0]}}); m[g][2'(c+d)] <= 8'(b&{8{c[0]}}); end
  end
  always_comb begin w = b; for (int i=0;i<4;i++) if (a[i]) w = w + 8'(m[c[1:0]][i]); end
  always @(negedge clk) begin q <= 8'(m[0][2]) + a; for (int i=0;i<8;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2
module c736000050(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [7:0][3:0] m [2]; logic dv; always @(posedge clk) dv <= ~dv;
    always @(negedge clk) begin q <= 8'(w) + a; p <= 8 * 1 ^ 8'(m[1][3]); end
  always @(posedge clk) if (b[2]) begin m[0*1+c%1][c[2:0]] <= 4'(a); if (q[0]) m[0*1+c%1][c[2:0]] <= 4'(a^q); else m[0*1+c%1][c[2:0]] <= 4'({8{e}}); end
  always_comb begin w = '0; for (int i=0;i<16;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/8][i%8]); end end
  always @(posedge clk) if (1) begin m[1*1+c%1][3'(c+d)][2] <= ^b; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7]};
endmodule

//C clk=2
module c736000051(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [1:0][7:0][3:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    assign w = 8'(m[0][q[2:0]]) ^ b;
  always @(posedge clk) begin q <= 8'(m[0][0]) + a;  end
  always @(posedge clk) if (e) begin m[d[0:0]][q[2:0]] = 4'(b); m[c[0:0]][3'(c+d)][3] = ^b; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7]};
endmodule

//C clk=2 rn
module c736000053(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [1:0][3:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) begin q <= q ^ 8'(m[c[0:0]][q[1:0]]) + a; p <= 8 * 1 ^ 8'(w); end
  assign w = 8'(m[0][d[1:0]]) ^ b;
  for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<2;k++) m[k][g] <= 0; end else if (1) begin if (e) m[d[0:0]][g] <= 8'(w); else m[d[0:0]][g] <= 8'(a^q); end
  end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3]};
endmodule

//C clk=2
module c736000054(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [7:0][3:0] m [2]; logic dv; always @(posedge clk) dv <= ~dv;
    always @(negedge clk) begin q <= q + 8'(m[0][0]) + a; p <= 8 * 1 ^ 8'(a); end
  for (genvar g=0; g<2; g++) begin : l
    always @(posedge clk) if (1) begin m[g][d[2:0]] <= 4'(w); if (a[1]) m[g][3'(c+d)] <= 4'({8{e}}); else m[g][3'(c+d)] <= 4'({8{e}}); end
  end
  assign w = 8'(m[0][3'(c+d)]) ^ b;
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7]};
endmodule

//C clk=2
module c736000056(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [31:0] o, output logic [7:0] q, p, w);
  logic [3:0][7:0][0:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always_comb begin w = '0; for (int i=0;i<32;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/8][i%8]); end end
  for (genvar g=0; g<8; g++) begin : l
    always @(negedge clk) if (a[g%8]) begin if (e) m[d[1:0]][g] <= 1'(b); else m[d[1:0]][g] <= 1'(q); m[d[1:0]][g] <= 1'({8{e}}); end
  end
  always @(negedge clk) begin q <= q + 8'(a) + a; if (e) p <= p + 8*1 + q; end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[2][4] , m[2][5] , m[2][6] , m[2][7] , m[3][0] , m[3][1] , m[3][2] , m[3][3] , m[3][4] , m[3][5] , m[3][6] , m[3][7]};
endmodule

//C clk=2 rn
module c736000057(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [31:0] o, output logic [7:0] q, p, w);
  logic [3:0][1:0] m [4]; logic dv; always @(posedge clk) dv <= ~dv;
    for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<4;k++) m[k][g] <= 0; end else if (b[2]) begin m[c[1:0]][g][1] <= ^b; m[d[1:0]][g] <= 2'({8{e}}); end
  end
  assign w = 8'(m[1][q[1:0]]) ^ b;
  always @(posedge clk) begin q <= 8'(w) + a;  end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2 rn
module c736000058(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [3:0][7:0][1:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) begin q <= 8'(m[1][5]) + a;  end
  assign w = 8'(m[3][a[2:0]]) ^ b;
  for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk or negedge rn) if (!rn) begin m[g] <= '0; end else if (e) begin m[g][3'(c+d)] <= 2'(a^q); m[g][w[2:0]] <= 2'(a^q); end
  end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[2][4] , m[2][5] , m[2][6] , m[2][7] , m[3][0] , m[3][1] , m[3][2] , m[3][3] , m[3][4] , m[3][5] , m[3][6] , m[3][7]};
endmodule

//C clk=2
module c736000059(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [7:0] o, output logic [7:0] q, p, w);
  logic [1:0][3:0][0:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) begin q <= 8'(m[1][0]) + a;  end
  for (genvar g=0; g<2; g++) begin : l
    always @(posedge clk) if (e) begin if (e) m[g][2'(c+d)] <= 1'({8{e}}); else m[g][2'(c+d)] <= 1'(w); end
  end
  always_comb begin w = b; for (int i=0;i<4;i++) if (a[i]) w = w + 8'(m[c[0:0]][i]); end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3]};
endmodule

//C clk=2
module c736000064(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [31:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0][1:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk) if (e) begin m[g][d[1:0]] <= 2'(a+b); end
  end
  always @(posedge clk) begin q <= q ^ 8'(m[c[1:0]][2'(c+d)]) + a; p <= 8 * 1 ^ 8'(m[3][2]); end
  assign w = 8'(m[2][a[1:0]]) ^ b;
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2
module c736000068(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0][3:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always_comb begin w = '0; for (int i=0;i<16;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/4][i%4]); end end
  always @(posedge clk) if (1) begin m[0*2+c%2][w[1:0]] <= 4'(q); end
  always @(posedge clk) begin q <= q + 8'(m[3][3]) + a; for (int i=0;i<8;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  always @(posedge clk) if (b[2]) begin m[1*2+c%2][d[1:0]] <= 4'(q); end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2 rn
module c736000070(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [7:0] m [2][4]; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(m[k[0:0]][0]); else f = f(k-1) ^ 8'(m[k[0:0]][0]); endfunction
  always @(posedge clk) begin q <= q ^ 8'(a) + a; if (e) p <= p + 8*1 + q; end
  for (genvar g=0; g<2; g++) begin : l
    always @(posedge clk or negedge rn) if (!rn) begin for (int k=0;k<4;k++) m[g][k] <= '0; end else if (a[g%8]) begin m[g][w[1:0]] <= 8'(q); end
  end
  always_comb begin w = b; for (int i=0;i<4;i++) if (a[i]) w = w + 8'(m[d[0:0]][i]); end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3]};
endmodule

//C clk=2
module c736000071(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [7:0] o, output logic [7:0] q, p, w);
  logic [1:0][1:0] m [2]; logic dv; always @(posedge clk) dv <= ~dv;
    always_comb begin w = b; for (int i=0;i<2;i++) if (a[i]) w = w + 8'(m[d[0:0]][i]); end
  always @(posedge clk) if (e) begin m[1*1+c%1][1'(c+d)] <= 2'(a+b); end
  always @(posedge clk) if (b[2]) begin m[0*1+c%1][w[0:0]] <= 2'(b&{8{c[0]}}); end
  always @(posedge dv) begin q <= q + 8'(m[1][0]) + a; p <= 8 * 1 ^ 8'(m[1][1]); end
  assign o = {m[0][0] , m[0][1] , m[1][0] , m[1][1]};
endmodule

//C clk=2
module c736000072(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [31:0] o, output logic [7:0] q, p, w);
  logic [0:0] m [4][8]; logic dv; always @(posedge clk) dv <= ~dv;
    always @(negedge clk) begin q <= q ^ 8'(a) + a; for (int i=0;i<3;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  for (genvar g=0; g<8; g++) begin : l
    always @(posedge clk) if (a[g%8]) begin m[c[1:0]][g] <= 1'(w); m[d[1:0]][g] <= m[d[1:0]][g] + 1'({8{e}}); end
  end
  always_comb begin w = b; for (int i=0;i<8;i++) if (a[i]) w = w + 8'(m[c[1:0]][i]); end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[0][4] , m[0][5] , m[0][6] , m[0][7] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[1][4] , m[1][5] , m[1][6] , m[1][7] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[2][4] , m[2][5] , m[2][6] , m[2][7] , m[3][0] , m[3][1] , m[3][2] , m[3][3] , m[3][4] , m[3][5] , m[3][6] , m[3][7]};
endmodule

//C clk=2 rn
module c736000073(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [15:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0][0:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) begin q <= q + 8'(m[c[1:0]][c[1:0]]) + a; for (int i=0;i<8;i++) p[i%8] <= p[(i+1)%8] ^ a[i%8]; end
  always_comb begin w = '0; for (int i=0;i<16;i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/4][i%4]); end end
  for (genvar g=0; g<4; g++) begin : l
    always @(posedge clk or negedge rn) if (!rn) begin m[g] <= '0; end else if (b[2]) begin m[g][2'(c+d)] <= 1'(a+b); m[g][w[1:0]] <= 1'(~a); end
  end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

//C clk=2
module c736000074(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [127:0] o, output logic [7:0] q, p, w);
  logic [3:0][3:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
    always @(posedge clk) begin q <= 8'(m[3][3]) + a; if (e) p <= p + 8*1 + q; end
  always @(posedge clk) if (e) begin m[d[1:0]][c[1:0]] <= 8'(a^q); if (q[0]) m[d[1:0]][q[1:0]] <= 8'(b&{8{c[0]}}); else m[d[1:0]][q[1:0]] <= 8'(a^q); end
  assign w = 8'(m[2][2'(c+d)]) ^ b;
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3] , m[2][0] , m[2][1] , m[2][2] , m[2][3] , m[3][0] , m[3][1] , m[3][2] , m[3][3]};
endmodule

module t(input  clk, input  rn_, input  e_, input [7:0] a__7_0_, input [7:0] b__7_0_, input [3:0] c__3_0_, input [3:0] d__3_0_, output [127:0] o0_o, output [7:0] o0_q, output [7:0] o0_p, output [7:0] o0_w, output [15:0] o1_o, output [7:0] o1_q, output [7:0] o1_p, output [7:0] o1_w, output [127:0] o2_o, output [7:0] o2_q, output [7:0] o2_p, output [7:0] o2_w, output [127:0] o3_o, output [7:0] o3_q, output [7:0] o3_p, output [7:0] o3_w, output [63:0] o4_o, output [7:0] o4_q, output [7:0] o4_p, output [7:0] o4_w, output [31:0] o5_o, output [7:0] o5_q, output [7:0] o5_p, output [7:0] o5_w, output [15:0] o6_o, output [7:0] o6_q, output [7:0] o6_p, output [7:0] o6_w, output [15:0] o7_o, output [7:0] o7_q, output [7:0] o7_p, output [7:0] o7_w, output [255:0] o8_o, output [7:0] o8_q, output [7:0] o8_p, output [7:0] o8_w, output [127:0] o9_o, output [7:0] o9_q, output [7:0] o9_p, output [7:0] o9_w, output [63:0] o10_o, output [7:0] o10_q, output [7:0] o10_p, output [7:0] o10_w, output [63:0] o11_o, output [7:0] o11_q, output [7:0] o11_p, output [7:0] o11_w, output [15:0] o12_o, output [7:0] o12_q, output [7:0] o12_p, output [7:0] o12_w, output [31:0] o13_o, output [7:0] o13_q, output [7:0] o13_p, output [7:0] o13_w, output [127:0] o14_o, output [7:0] o14_q, output [7:0] o14_p, output [7:0] o14_w, output [3:0] o15_o, output [7:0] o15_q, output [7:0] o15_p, output [7:0] o15_w, output [7:0] o16_o, output [7:0] o16_q, output [7:0] o16_p, output [7:0] o16_w, output [15:0] o17_o, output [7:0] o17_q, output [7:0] o17_p, output [7:0] o17_w, output [7:0] o18_o, output [7:0] o18_q, output [7:0] o18_p, output [7:0] o18_w, output [31:0] o19_o, output [7:0] o19_q, output [7:0] o19_p, output [7:0] o19_w, output [127:0] o20_o, output [7:0] o20_q, output [7:0] o20_p, output [7:0] o20_w, output [31:0] o21_o, output [7:0] o21_q, output [7:0] o21_p, output [7:0] o21_w, output [63:0] o22_o, output [7:0] o22_q, output [7:0] o22_p, output [7:0] o22_w, output [63:0] o23_o, output [7:0] o23_q, output [7:0] o23_p, output [7:0] o23_w, output [255:0] o24_o, output [7:0] o24_q, output [7:0] o24_p, output [7:0] o24_w, output [63:0] o25_o, output [7:0] o25_q, output [7:0] o25_p, output [7:0] o25_w, output [31:0] o26_o, output [7:0] o26_q, output [7:0] o26_p, output [7:0] o26_w, output [31:0] o27_o, output [7:0] o27_q, output [7:0] o27_p, output [7:0] o27_w, output [63:0] o28_o, output [7:0] o28_q, output [7:0] o28_p, output [7:0] o28_w, output [63:0] o29_o, output [7:0] o29_q, output [7:0] o29_p, output [7:0] o29_w, output [31:0] o30_o, output [7:0] o30_q, output [7:0] o30_p, output [7:0] o30_w, output [7:0] o31_o, output [7:0] o31_q, output [7:0] o31_p, output [7:0] o31_w, output [127:0] o32_o, output [7:0] o32_q, output [7:0] o32_p, output [7:0] o32_w, output [63:0] o33_o, output [7:0] o33_q, output [7:0] o33_p, output [7:0] o33_w, output [63:0] o34_o, output [7:0] o34_q, output [7:0] o34_p, output [7:0] o34_w, output [63:0] o35_o, output [7:0] o35_q, output [7:0] o35_p, output [7:0] o35_w, output [63:0] o36_o, output [7:0] o36_q, output [7:0] o36_p, output [7:0] o36_w, output [31:0] o37_o, output [7:0] o37_q, output [7:0] o37_p, output [7:0] o37_w, output [31:0] o38_o, output [7:0] o38_q, output [7:0] o38_p, output [7:0] o38_w, output [63:0] o39_o, output [7:0] o39_q, output [7:0] o39_p, output [7:0] o39_w, output [7:0] o40_o, output [7:0] o40_q, output [7:0] o40_p, output [7:0] o40_w, output [31:0] o41_o, output [7:0] o41_q, output [7:0] o41_p, output [7:0] o41_w, output [63:0] o42_o, output [7:0] o42_q, output [7:0] o42_p, output [7:0] o42_w, output [63:0] o43_o, output [7:0] o43_q, output [7:0] o43_p, output [7:0] o43_w, output [7:0] o44_o, output [7:0] o44_q, output [7:0] o44_p, output [7:0] o44_w, output [31:0] o45_o, output [7:0] o45_q, output [7:0] o45_p, output [7:0] o45_w, output [15:0] o46_o, output [7:0] o46_q, output [7:0] o46_p, output [7:0] o46_w, output [127:0] o47_o, output [7:0] o47_q, output [7:0] o47_p, output [7:0] o47_w);
 c736000001 u0(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o0_o), .q(o0_q), .p(o0_p), .w(o0_w));
 c736000002 u1(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o1_o), .q(o1_q), .p(o1_p), .w(o1_w));
 c736000004 u2(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o2_o), .q(o2_q), .p(o2_p), .w(o2_w));
 c736000006 u3(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o3_o), .q(o3_q), .p(o3_p), .w(o3_w));
 c736000008 u4(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o4_o), .q(o4_q), .p(o4_p), .w(o4_w));
 c736000010 u5(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o5_o), .q(o5_q), .p(o5_p), .w(o5_w));
 c736000011 u6(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o6_o), .q(o6_q), .p(o6_p), .w(o6_w));
 c736000012 u7(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o7_o), .q(o7_q), .p(o7_p), .w(o7_w));
 c736000013 u8(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o8_o), .q(o8_q), .p(o8_p), .w(o8_w));
 c736000014 u9(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o9_o), .q(o9_q), .p(o9_p), .w(o9_w));
 c736000016 u10(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o10_o), .q(o10_q), .p(o10_p), .w(o10_w));
 c736000017 u11(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o11_o), .q(o11_q), .p(o11_p), .w(o11_w));
 c736000018 u12(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o12_o), .q(o12_q), .p(o12_p), .w(o12_w));
 c736000021 u13(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o13_o), .q(o13_q), .p(o13_p), .w(o13_w));
 c736000023 u14(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o14_o), .q(o14_q), .p(o14_p), .w(o14_w));
 c736000024 u15(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o15_o), .q(o15_q), .p(o15_p), .w(o15_w));
 c736000025 u16(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o16_o), .q(o16_q), .p(o16_p), .w(o16_w));
 c736000029 u17(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o17_o), .q(o17_q), .p(o17_p), .w(o17_w));
 c736000030 u18(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o18_o), .q(o18_q), .p(o18_p), .w(o18_w));
 c736000032 u19(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o19_o), .q(o19_q), .p(o19_p), .w(o19_w));
 c736000034 u20(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o20_o), .q(o20_q), .p(o20_p), .w(o20_w));
 c736000035 u21(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o21_o), .q(o21_q), .p(o21_p), .w(o21_w));
 c736000036 u22(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o22_o), .q(o22_q), .p(o22_p), .w(o22_w));
 c736000037 u23(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o23_o), .q(o23_q), .p(o23_p), .w(o23_w));
 c736000038 u24(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o24_o), .q(o24_q), .p(o24_p), .w(o24_w));
 c736000039 u25(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o25_o), .q(o25_q), .p(o25_p), .w(o25_w));
 c736000040 u26(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o26_o), .q(o26_q), .p(o26_p), .w(o26_w));
 c736000042 u27(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o27_o), .q(o27_q), .p(o27_p), .w(o27_w));
 c736000043 u28(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o28_o), .q(o28_q), .p(o28_p), .w(o28_w));
 c736000045 u29(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o29_o), .q(o29_q), .p(o29_p), .w(o29_w));
 c736000046 u30(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o30_o), .q(o30_q), .p(o30_p), .w(o30_w));
 c736000047 u31(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o31_o), .q(o31_q), .p(o31_p), .w(o31_w));
 c736000049 u32(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o32_o), .q(o32_q), .p(o32_p), .w(o32_w));
 c736000050 u33(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o33_o), .q(o33_q), .p(o33_p), .w(o33_w));
 c736000051 u34(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o34_o), .q(o34_q), .p(o34_p), .w(o34_w));
 c736000053 u35(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o35_o), .q(o35_q), .p(o35_p), .w(o35_w));
 c736000054 u36(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o36_o), .q(o36_q), .p(o36_p), .w(o36_w));
 c736000056 u37(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o37_o), .q(o37_q), .p(o37_p), .w(o37_w));
 c736000057 u38(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o38_o), .q(o38_q), .p(o38_p), .w(o38_w));
 c736000058 u39(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o39_o), .q(o39_q), .p(o39_p), .w(o39_w));
 c736000059 u40(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o40_o), .q(o40_q), .p(o40_p), .w(o40_w));
 c736000064 u41(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o41_o), .q(o41_q), .p(o41_p), .w(o41_w));
 c736000068 u42(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o42_o), .q(o42_q), .p(o42_p), .w(o42_w));
 c736000070 u43(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o43_o), .q(o43_q), .p(o43_p), .w(o43_w));
 c736000071 u44(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o44_o), .q(o44_q), .p(o44_p), .w(o44_w));
 c736000072 u45(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o45_o), .q(o45_q), .p(o45_p), .w(o45_w));
 c736000073 u46(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o46_o), .q(o46_q), .p(o46_p), .w(o46_w));
 c736000074 u47(.clk(clk), .rn(rn_), .e(e_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__3_0_), .o(o47_o), .q(o47_q), .p(o47_p), .w(o47_w));
endmodule
