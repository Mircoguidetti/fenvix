//C clk=2
module c736000000(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv;
  always @(negedge dv) tg = tg ^ d[1];
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(posedge clk) en <= d[2];
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge (rc == 2)) begin c <= ((c | a) + d); p[0] <= (d + (d & a)); q[3:0] <= (c ^ d); c <= ((b | {rc,dv}) - {rc,dv}); p[0] <= b; q[3:0] <= ((b | b) & (d + b)); m[rc[1:0]] <= ((d | {rc,dv}) & (a | d)); end //M
  always @(posedge rc[1] or negedge tg) begin a <= ((m[d[1:0]] | p[0]) + d); b <= a; q[7:4] <= w2; a <= d; b <= ((q[5:2] & d) ^ (c | p[1])); q[7:4] <= ((p[0] - w1) ^ (d + a)); end
  always @(negedge tg) begin p[1] <= w1; p[1] <= {rc,dv}; end
  logic [7:0] g; for (genvar i=0;i<2;i++) always @(negedge rc[0]) g[i*4 +: 4] <= b + 4'(i);
  assign w1 = q[3:0] & c;
  assign w2 = a | b;
  assign o = {g, a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000001(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= dv ^ d[0];
  always @(negedge clk) tg <= ~tg;
  always @(posedge clk) rc <= rc + 1;
  always @(posedge clk) en <= d[2];
  wire m1 = rc[1:0] == 1;
  wire [3:0] w1, w2;
  always @(posedge rst) begin if (^({rc,dv} | w2)) q[7:4] <= ((b - b) | (q[5:2] & c)); p[1] <= ((p[0] + m[d[1:0]]) + (b + q[5:2])); end
  always @(negedge (rc == 2)) m[d[3:2]] <= ({rc,dv} ^ (d & m[d[1:0]]));
  always @(posedge rst) begin q[3:0] <= m[d[1:0]]; if (^(a - w1)) q[3:0] <= (w1 & d); end
  always @(posedge rc[1]) begin b[2] <= ^(w2 + c); a[d[1:0]] <= ^(w1 & w1); p[0] <= ((c - w2) ^ (d ^ m[a[1:0]])); end
  always @(negedge clk or posedge dv) begin c <= ((4'(tg) ^ a) & (q[5:2] - p[0])); end
  assign w1 = q[3:0] & q[7:4];
  assign w2 = p[1] | {4{tg}};
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000004(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= dv ^ d[0];
  always @(negedge clk) tg <= ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(negedge clk) en <= d[2] ^ tg;
  wire m1 = dv | rst;
  wire [3:0] w1, w2;
  always @(negedge (dv ^ tg)) begin a <= {rc,dv}; q[3:0] <= (m[d[1:0]] | (q[5:2] ^ m[a[1:0]])); b <= b; end
  always @(negedge dv iff tg) begin c[2] <= ^p[0]; q[7:4] <= (d ^ (4'(tg) + d)); c <= ((d | p[1]) | a); q[7:4] <= c; end
  always @(negedge tg iff en) begin p[0] <= (w1 - (b | w1)); m[1] <= m[d[1:0]]; end //M
  always @(posedge (rc == 2) or posedge dv) begin p[1] <= ((a | w2) & m[a[1:0]]); end
  assign w1 = p[0] & q[7:4];
  assign w2 = p[1] | m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000005(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(negedge clk) tg <= tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always @(negedge clk) en <= d[2] ^ tg;
  wire m1 = dv ^ tg;
  wire [3:0] w1, w2;
  always @(negedge (dv ^ tg)) begin if (^(p[0] - m[a[1:0]])) a <= m[d[1:0]]; end
  always @(negedge tg) begin c <= (p[0] | (c ^ 4'(tg))); q[7:4] <= ((b ^ w2) & (p[1] + q[5:2])); end
  always @(negedge clk) begin q[3:0] <= ((b & m[d[1:0]]) - (4'(tg) + m[d[1:0]])); if (^(w2 - c)) p[1] <= w1; p[0] <= q[5:2]; if (^d) q[3:0] <= ((q[5:2] | w1) & (b - {rc,dv})); p[1] <= q[5:2]; p[0] <= ((4'(tg) - b) | ({rc,dv} & w1)); end
  always @(posedge (clk & en)) m[d[3:2]] <= ((b + c) | (p[1] & d));
  always @(negedge (dv ^ tg)) begin if (^(m[d[1:0]] ^ b)) b <= ((c ^ m[d[1:0]]) | (4'(tg) | a)); end
  assign w1 = p[0] + q[7:4];
  assign w2 = a - m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000006(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= dv ^ d[0];
  always @(posedge clk) tg = ~tg;
  always @(posedge clk) rc <= rc + 1;
  always @(posedge clk) en <= d[2];
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge tg) begin b <= ((4'(tg) + 4'(tg)) + (w1 ^ m[d[1:0]])); p[1] <= (4'(tg) ^ w1); end
  always @(posedge dv) begin if (^(d - q[5:2])) q[7:4] <= ((p[0] - w1) & p[0]); q[7:4] <= m[a[1:0]]; end
  always @(posedge rst) begin a <= (4'(tg) ^ w2); if (^w1) q[3:0] <= w1; end
  always @(negedge (rc == 2) or negedge tg) begin p[0] <= ((q[5:2] - w2) | q[5:2]); p[0] <= p[1]; m[d[1:0]] <= w1; end //M
  always @(negedge (clk & en) iff d[3]) begin if (^c) c <= ((b ^ {rc,dv}) - (c & d)); c <= ((m[d[1:0]] - d) ^ 4'(tg)); end
  assign w1 = p[0] ^ c;
  assign w2 = p[1] | m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000008(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv;
  always @(posedge dv) tg <= tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always @(posedge clk) en <= d[2];
  wire m1 = rc[1:0] == 1;
  wire [3:0] w1, w2;
  always @(negedge m1 iff a[0]) begin p[1] <= p[1]; end
  always @(posedge rc[1] or posedge dv) begin b <= ((c - a) + w1); q[7:4] <= (({rc,dv} & m[a[1:0]]) | (m[d[1:0]] - m[a[1:0]])); end
  always @(negedge (rc == 2)) begin c <= p[0]; a <= 4'(tg); q[3:0] <= ((m[d[1:0]] ^ d) ^ d); end
  always @(posedge rc[1] or posedge dv) begin p[0] <= (d - (w2 | d)); end
  always @(negedge rst iff tg) m[d[3:2]] <= {rc,dv};
  assign w1 = b + p[1];
  assign w2 = p[1] - m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000009(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = dv ^ d[0];
  always @(posedge dv) tg <= tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always @(posedge clk) en <= d[2];
  wire m1 = dv | rst;
  wire [3:0] w1, w2;
  always @(negedge rst or posedge dv) begin a <= (({rc,dv} & a) & (4'(tg) + w1)); if (^(p[0] + m[a[1:0]])) q[3:0] <= ((m[a[1:0]] + 4'(tg)) | (m[d[1:0]] ^ 4'(tg))); c <= (c & d); if (^(b ^ 4'(tg))) a <= d; q[3:0] <= 4'(tg); c <= q[5:2]; end
  always @(posedge (rc == 2)) m[d[3:2]] <= (c - (b - {rc,dv}));
  always @(negedge (dv ^ tg)) begin if (^b) p[0] <= 4'(tg); end
  always @(posedge tg) begin q[7:4] <= w1; p[1] <= ((m[a[1:0]] + w1) & (w1 + p[1])); b <= 4'(tg); end
  assign w1 = q[3:0] & p[1];
  assign w2 = w1 | b;
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000010(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= dv ^ d[0];
  always @(posedge dv) tg <= ~tg;
  always @(posedge clk) rc <= rc + 1;
  always_latch if (!clk) en = d[2];
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(negedge rc[1]) begin if (^(w1 - b)) b <= w1; p[0] <= m[d[1:0]]; end
  always @(negedge tg) begin if (^(w2 - d)) q[3:0] <= d; q[3:0] <= (w1 + (w1 - p[0])); m[rc[1:0]] <= a; end //M
  always @(negedge m1 iff en) begin q[7:4] <= (({rc,dv} & m[a[1:0]]) - {rc,dv}); a <= (d - (m[a[1:0]] | d)); p[1] <= w2; q[7:4] <= w1; if (^(w2 | q[5:2])) a <= ((w1 - 4'(tg)) | (q[5:2] & p[0])); p[1] <= b; end
  always @(posedge m1 or negedge rst) begin c <= ((a + w1) - d); c <= ((d + b) + (a ^ w1)); end
  assign w1 = b + d;
  assign w2 = p[1] ^ {4{tg}};
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000012(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv;
  always @(posedge clk) tg = tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  assign en = d[2];
  wire m1 = dv ^ tg;
  wire [3:0] w1, w2;
  always @(negedge (clk & en) iff tg) begin a[d[1:0]] <= ^(w2 | {rc,dv}); q[7:4] <= ((w1 - c) - p[0]); p[1] <= ((m[a[1:0]] & b) ^ m[a[1:0]]); end
  always @(posedge rc[0]) begin c[d[1:0]] <= ^(w2 + {rc,dv}); c[2] <= ^(d | p[0]); end
  always @(posedge m1) begin p[0] <= b; if (^(c ^ w2)) b <= m[a[1:0]]; q[3:0] <= (b - (m[d[1:0]] | 4'(tg))); end
  always @(posedge (rc == 2)) m[d[3:2]] <= w2;
  assign w1 = a ^ c;
  assign w2 = w1 ^ m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000014(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(posedge dv) tg <= tg ^ d[1];
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(negedge clk) en <= d[2] ^ tg;
  wire m1 = rc[1:0] == 1;
  wire [3:0] w1, w2;
  always @(posedge tg or posedge dv) begin p[1] <= {rc,dv}; p[1] <= a; end
  always @(posedge dv iff en) m[d[3:2]] <= ((m[a[1:0]] & m[a[1:0]]) | (p[1] + w1));
  always @(negedge clk or posedge dv) begin q[7:4] = ((c + w1) | w2); if (^(w2 ^ {rc,dv})) b <= ((w2 ^ m[d[1:0]]) | ({rc,dv} | q[5:2])); if (^(c & p[0])) q[7:4] = ((w1 & d) - (q[5:2] - q[5:2])); b <= ((d + p[1]) + (w2 & d)); end
  always @(posedge (rc == 2) or negedge rst) begin q[3:0] = (m[d[1:0]] - a); c <= w1; end
  always @(negedge (rc == 2)) begin p[0] <= ((b - b) ^ w1); if (^(w1 + b)) a <= (({rc,dv} - b) & (m[a[1:0]] | m[d[1:0]])); end
  assign w1 = p[0] + q[7:4];
  assign w2 = p[1] - b;
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000015(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(negedge clk) tg <= tg ^ d[1];
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  assign en = d[2];
  wire m1 = dv | rst;
  wire [3:0] w1, w2;
  always @(negedge (clk & en)) begin c <= ((w2 - d) ^ (b | w2)); end
  always @(posedge clk) begin q[3:0] <= p[0]; p[0] <= (4'(tg) + (q[5:2] - p[0])); q[7:4] <= w2; q[3:0] <= ((b ^ b) & p[0]); p[0] <= c; if (^(a & 4'(tg))) q[7:4] <= (d ^ (b | p[0])); end
  always @(posedge m1) m[d[3:2]] <= {rc,dv};
  always @(posedge rc[0]) begin a <= d; p[1] <= w1; b <= (d ^ (q[5:2] | w2)); a <= c; p[1] <= (m[d[1:0]] + d); b <= ((q[5:2] ^ m[d[1:0]]) - d); end
  assign w1 = b ^ c;
  assign w2 = w1 ^ {4{tg}};
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000017(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= dv ^ d[0];
  always @(negedge clk) tg = ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(posedge clk) en <= d[2];
  wire m1 = dv | rst;
  wire [3:0] w1, w2;
  always @(posedge clk) m[d[3:2]] <= (({rc,dv} ^ m[a[1:0]]) - (b & p[0]));
  always @(posedge (clk & en) iff en) begin if (^b) c <= m[a[1:0]]; b <= d; if (^(w1 | p[0])) q[3:0] <= ((q[5:2] ^ c) & m[a[1:0]]); end
  always @(negedge rc[0]) begin if (^(q[5:2] - 4'(tg))) a <= (w2 & (a ^ m[d[1:0]])); p[0] <= ({rc,dv} & (q[5:2] - {rc,dv})); p[1] <= b; end
  always @(posedge rst or posedge dv) begin q[7:4] <= ((q[5:2] & w1) | (d & b)); if (^(c ^ b)) q[7:4] <= c; end
  assign w1 = a ^ p[1];
  assign w2 = p[1] | b;
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000018(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(posedge dv) tg <= ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always_latch if (!clk) en = d[2];
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge clk iff tg) begin p[0] <= a; b <= ((w1 - q[5:2]) - c); if (^(b + d)) p[0] <= ((m[a[1:0]] & w1) + m[d[1:0]]); if (^(w1 | q[5:2])) b <= w2; end
  always @(posedge rst) begin p[1] <= ((m[d[1:0]] + c) + (c - a)); p[1] <= (q[5:2] + (q[5:2] - w2)); end
  always @(negedge tg) m[d[3:2]] <= ((w2 & m[d[1:0]]) & (c ^ a));
  always @(negedge tg) begin c[a[1:0]] <= ^(b ^ p[0]); end
  always @(posedge (rc == 2)) begin a <= p[0]; q[7:4] <= a; q[3:0] <= (b | {rc,dv}); a <= ((d & w2) - (p[1] ^ d)); q[7:4] <= (q[5:2] ^ (w2 ^ m[a[1:0]])); if (^(w1 | a)) q[3:0] <= ((b | {rc,dv}) + (d ^ b)); end
  assign w1 = b + q[7:4];
  assign w2 = p[1] ^ {4{tg}};
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000021(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(negedge dv) tg <= ~tg;
  always @(posedge clk) rc <= rc + 1;
  always_latch if (!clk) en = d[2];
  wire m1 = dv | rst;
  wire [3:0] w1, w2;
  always @(posedge (rc == 2) or posedge rst) begin if (rst) begin q[3:0] <= 0; c <= 0; b <= 5; end else begin if (^c) q[3:0] <= c; if (^(m[a[1:0]] ^ 4'(tg))) c <= ((d ^ p[1]) ^ (4'(tg) + m[a[1:0]])); b[2] <= ^({rc,dv} + 4'(tg)); end end
  always @(negedge clk or posedge rst) begin if (rst) begin a <= 0; end else begin a <= ((a - m[d[1:0]]) - m[a[1:0]]); a <= w1; end end
  always @(negedge (clk & en)) begin q[7:4] <= ((w1 ^ c) ^ (d & w1)); end
  always @(posedge (clk & en) iff d[3]) m[d[3:2]] <= ((p[0] | m[a[1:0]]) | c);
  always @(negedge (rc == 2) or negedge rst) begin if (^(b | p[0])) p[1] = w1; end
  always @(posedge (rc == 2)) begin p[0] = (p[1] ^ (m[a[1:0]] | w1)); p[0] = 4'(tg); end
  assign w1 = a ^ c;
  assign w2 = p[1] - m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000022(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv & ~rst;
  always @(posedge clk) tg <= tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always_latch if (!clk) en = d[2];
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge clk or posedge dv) m[d[3:2]] <= ((4'(tg) & {rc,dv}) & (a ^ d));
  always @(posedge (clk & en)) begin p[0] <= (w2 - (w1 | m[d[1:0]])); q[7:4] <= ((a - {rc,dv}) | (d ^ {rc,dv})); a <= ((m[d[1:0]] | m[a[1:0]]) ^ (b & c)); end
  logic [7:0] g; for (genvar i=0;i<2;i++) always @(negedge rc[1]) g[i*4 +: 4] <= ((w2 & p[1]) ^ (d ^ m[d[1:0]])) + 4'(i);
  always @(negedge (dv ^ tg) or posedge dv) begin p[1] <= ((m[d[1:0]] ^ {rc,dv}) - w1); q[3:0] <= a; end
  always @(posedge (rc == 2)) begin c <= m[d[1:0]]; if (^(a ^ d)) b <= ((b - m[a[1:0]]) + p[0]); c <= p[0]; b <= ((q[5:2] - d) + a); end
  assign w1 = q[3:0] ^ c;
  assign w2 = a ^ {4{tg}};
  assign o = {g, a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000023(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv & ~rst;
  always @(posedge clk) tg <= ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(negedge clk) en <= d[2] ^ tg;
  wire m1 = en ? dv : tg;
  wire [3:0] w1, w2;
  always @(posedge m1) begin if (^m[d[1:0]]) c <= ((q[5:2] ^ b) | (4'(tg) ^ w1)); end
  always @(negedge rc[1] iff en) begin p[0] <= ((c - b) | (d - {rc,dv})); q[7:4] <= (p[1] + b); q[3:0] <= a; m[d[1:0]] <= ((p[0] - b) ^ (a | m[a[1:0]])); end //M
  always @(posedge clk) begin a <= ((m[d[1:0]] | a) | (w1 | w2)); if (^(m[a[1:0]] - p[0])) p[1] <= (a ^ (d | {rc,dv})); end
  always @(posedge (rc == 2) iff d[3]) begin b <= p[1]; b <= a; end
  assign w1 = a + d;
  assign w2 = w1 - m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000024(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = dv ^ d[0];
  always @(negedge dv) tg = ~tg;
  always @(posedge clk) rc <= rc + 1;
  assign en = d[2];
  wire m1 = en ? dv : tg;
  wire [3:0] w1, w2;
  always @(posedge rst) begin c <= ((d - a) + m[a[1:0]]); p[1] <= (p[1] - (p[0] - m[d[1:0]])); b[d[1:0]] <= ^(m[a[1:0]] & b); c <= (({rc,dv} | c) & w1); if (^(w2 + d)) p[1] <= (d | (w2 & q[5:2])); b <= ((d ^ d) | d); end
  always @(negedge clk) begin a <= ((p[1] + 4'(tg)) | (c - p[0])); a <= p[1]; end
  always @(posedge tg iff d[3]) begin q[7:4] <= (w1 + d); if (^w1) q[3:0] <= p[0]; p[0] <= ((d | b) - (w1 | m[a[1:0]])); q[7:4] <= ((a | w1) + (p[0] + q[5:2])); if (^m[a[1:0]]) q[3:0] <= p[1]; p[0] <= ((m[d[1:0]] + c) | (4'(tg) ^ p[0])); end
  always @(negedge rc[0] iff d[3]) m[d[3:2]] <= (d + (w1 | p[0]));
  assign w1 = p[0] & p[1];
  assign w2 = w1 - b;
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000026(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv;
  always @(posedge clk) tg = tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  assign en = d[2];
  wire m1 = dv | rst;
  wire [3:0] w1, w2;
  always @(negedge clk) begin q[7:4] = (w1 ^ (p[1] ^ w1)); if (^(w1 ^ m[a[1:0]])) q[3:0] = ((d & p[1]) + (m[d[1:0]] & a)); c = d; end
  always @(posedge (dv ^ tg) iff d[3]) begin p[1] = ((d | p[0]) & (w1 & w2)); b = ((w2 - {rc,dv}) ^ m[a[1:0]]); if (^(p[0] - p[0])) p[0] = w2; p[1] = q[5:2]; b = (b ^ (4'(tg) | b)); if (^p[0]) p[0] = m[d[1:0]]; end
  always @(negedge m1) begin a = b; a = ((m[d[1:0]] | w1) | ({rc,dv} - w2)); m[d[1:0]] <= q[5:2]; end //M
  logic [7:0] g; for (genvar i=0;i<2;i++) always @(posedge rc[1]) g[i*4 +: 4] <= ((p[1] & b) + (a + p[0])) + 4'(i);
  assign w1 = p[0] + d;
  assign w2 = p[1] ^ b;
  assign o = {g, a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000027(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv & ~rst;
  always @(posedge dv) tg = ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(negedge clk) en <= d[2] ^ tg;
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge m1) begin a <= c; if (^{rc,dv}) q[7:4] <= (({rc,dv} & m[a[1:0]]) + (d | d)); c[d[1:0]] <= ^(w1 - p[1]); end
  always @(negedge dv iff tg) begin q[3:0] <= ((m[d[1:0]] ^ {rc,dv}) + (4'(tg) | 4'(tg))); q[3:0] <= ((q[5:2] | {rc,dv}) + (w2 & w1)); end
  always @(negedge (rc == 2) or posedge dv) m[d[3:2]] <= ((p[1] ^ m[a[1:0]]) - 4'(tg));
  always @(posedge rst iff en) begin p[0] <= d; if (^(p[0] - w1)) b <= ((w1 ^ b) - (w1 ^ c)); p[0] <= {rc,dv}; b <= ((m[d[1:0]] & m[d[1:0]]) - d); end
  always @(negedge (dv ^ tg) iff en) begin if (^b) p[1] <= 4'(tg); p[1] <= ((w1 ^ w2) + (c | m[a[1:0]])); end
  assign w1 = q[3:0] & p[1];
  assign w2 = w1 ^ {4{tg}};
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000028(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv;
  always @(negedge dv) tg <= tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always @(posedge clk) en <= d[2];
  wire m1 = rc[1:0] == 1;
  wire [3:0] w1, w2;
  always @(negedge rst iff a[0]) begin c <= w2; if (^m[a[1:0]]) b <= ((m[d[1:0]] | m[a[1:0]]) + d); q[3:0] <= {rc,dv}; c <= (a + (m[a[1:0]] & p[0])); b <= {rc,dv}; q[3:0] <= ((p[1] | m[a[1:0]]) ^ w1); m[a[1:0]] <= p[1]; end //M
  always @(posedge rc[1]) begin p[0] <= ((p[0] + p[0]) ^ c); q[7:4] <= 4'(tg); if (^(m[a[1:0]] ^ w2)) p[0] <= ((q[5:2] - m[d[1:0]]) + (p[1] ^ b)); q[7:4] <= {rc,dv}; end
  always @(posedge clk iff d[3]) begin a <= ((p[1] & {rc,dv}) + p[1]); end
  always @(negedge (dv ^ tg)) begin p[1] <= (w2 & w1); end
  assign w1 = a + p[1];
  assign w2 = w1 ^ m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000031(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= dv ^ d[0];
  always @(negedge dv) tg = ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  assign en = d[2];
  wire m1 = ~clk;
  wire [3:0] w1, w2;
  always @(negedge (rc == 2)) begin q[3:0] <= ((c - w1) ^ c); end
  always @(posedge rc[1] or posedge dv) begin c[d[1:0]] <= ^p[0]; if (^a) q[7:4] <= w1; end
  always @(negedge clk iff d[3]) begin p[1] <= (w1 + (p[1] - {rc,dv})); if (^(a - m[d[1:0]])) p[0] <= (4'(tg) & 4'(tg)); p[1] <= w2; p[0] <= m[a[1:0]]; end
  always @(negedge m1) m[d[3:2]] <= d;
  always @(negedge m1) begin a <= (w1 | (p[1] ^ a)); b <= c; if (^d) a <= 4'(tg); if (^m[a[1:0]]) b <= ((c - {rc,dv}) | b); end
  assign w1 = b & d;
  assign w2 = a - {4{tg}};
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000032(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(posedge dv) tg <= ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(negedge clk) en <= d[2] ^ tg;
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge dv) m[d[3:2]] <= ((c - w1) - (c - b));
  always @(posedge rst) begin q[3:0] <= c; q[7:4] <= ((b - p[1]) + p[0]); q[3:0] <= ((m[a[1:0]] & q[5:2]) + (w1 - 4'(tg))); q[7:4] <= ((m[d[1:0]] ^ 4'(tg)) ^ m[a[1:0]]); end
  always @(posedge (clk & en)) begin p[1] <= w1; p[0] <= (c & m[d[1:0]]); end
  always @(negedge (clk & en) iff a[0]) begin if (^b) a <= ((q[5:2] ^ c) - (w2 - c)); end
  always @(posedge rc[1] or posedge dv) begin if (^(a - q[5:2])) c <= (m[d[1:0]] ^ b); b[a[1:0]] <= ^(q[5:2] ^ w1); c <= d; if (^w1) b <= p[0]; end
  assign w1 = p[0] & q[7:4];
  assign w2 = a - m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000033(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv;
  always @(posedge clk) tg <= ~tg;
  always @(posedge clk) rc <= rc + 1;
  always_latch if (!clk) en = d[2];
  wire m1 = ~clk;
  wire [3:0] w1, w2;
  always @(negedge rst) m[d[3:2]] <= ((w2 ^ c) & (a & a));
  always @(negedge dv iff en) begin q[7:4] <= (p[0] ^ m[d[1:0]]); c[a[1:0]] <= ^(d & p[1]); q[7:4] <= ((c | b) ^ p[0]); c <= c; end
  always @(posedge dv) begin if (^m[d[1:0]]) a <= m[d[1:0]]; b <= (d ^ w1); end
  always @(negedge m1) begin if (^c) p[0] <= ((w2 - m[a[1:0]]) - (b | m[d[1:0]])); if (^b) q[3:0] <= ((p[0] & d) + p[1]); end
  logic [7:0] g; for (genvar i=0;i<2;i++) always @(posedge tg) g[i*4 +: 4] <= (b + ({rc,dv} & d)) + 4'(i);
  always @(negedge dv) begin if (^(w1 & p[1])) p[1] <= (q[5:2] | 4'(tg)); p[1] <= {rc,dv}; end
  assign w1 = p[0] + q[7:4];
  assign w2 = p[1] ^ m[c[1:0]];
  assign o = {g, a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000034(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(posedge clk) tg <= tg ^ d[1];
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  assign en = d[2];
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge tg) begin if (^(d & p[1])) q[3:0] <= (m[d[1:0]] - {rc,dv}); b <= (q[5:2] | d); q[3:0] <= (d & d); b <= w2; end
  always @(posedge rc[0] iff tg) begin a[a[1:0]] <= ^p[1]; end
  always @(negedge tg) begin c <= (p[1] ^ (d ^ d)); if (^(w2 ^ m[a[1:0]])) c <= (({rc,dv} - q[5:2]) - (w1 + w1)); end
  always @(negedge rc[1]) begin p[1] <= ((d | p[1]) + (b + m[d[1:0]])); if (^(p[1] + m[a[1:0]])) q[7:4] <= ((m[a[1:0]] ^ m[a[1:0]]) + (w1 | p[1])); p[0] <= d; p[1] <= (w1 & (w2 ^ p[1])); q[7:4] <= (p[0] + (a & a)); if (^(d - d)) p[0] <= p[1]; m[1] <= d; end //M
  assign w1 = p[0] + d;
  assign w2 = a - b;
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000036(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= dv ^ d[0];
  always @(posedge dv) tg <= tg ^ d[1];
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always_latch if (!clk) en = d[2];
  wire m1 = dv | rst;
  wire [3:0] w1, w2;
  always @(posedge (rc == 2)) begin q[7:4] <= 4'(tg); a <= p[1]; if (^4'(tg)) b <= (({rc,dv} ^ a) - d); m[1] <= ((m[d[1:0]] - d) - (a - a)); end //M
  always @(negedge m1 iff d[3]) begin p[1] <= q[5:2]; if (^m[a[1:0]]) p[1] <= ((w2 + b) ^ {rc,dv}); end
  always @(negedge (rc == 2)) begin c <= (w1 & (w2 + c)); p[0] <= b; end
  always @(negedge rst or negedge tg) begin if (^(c | q[5:2])) q[3:0] <= ((d & d) - q[5:2]); q[3:0] <= w2; end
  assign w1 = a & c;
  assign w2 = a ^ m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000037(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = dv ^ d[0];
  always @(posedge clk) tg <= ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(posedge clk) en <= d[2];
  wire m1 = dv ^ tg;
  wire [3:0] w1, w2;
  always @(posedge clk) m[d[3:2]] <= ((m[d[1:0]] - q[5:2]) - m[d[1:0]]);
  always @(negedge rst or negedge tg) begin p[0] <= (d ^ b); a = ((p[0] | d) ^ (b + p[0])); c <= m[a[1:0]]; p[0] <= ((4'(tg) - p[0]) + (w1 | p[1])); a = w1; c <= (({rc,dv} ^ w2) | (m[a[1:0]] + w1)); end
  always @(posedge (dv ^ tg) iff tg) begin p[1] <= w1; end
  always @(posedge rc[1]) begin q[7:4] = {rc,dv}; if (^(m[a[1:0]] ^ q[5:2])) b = {rc,dv}; q[3:0] = (m[d[1:0]] | (w1 ^ w1)); q[7:4] = a; b = ((b - p[0]) & w1); q[3:0] = (({rc,dv} ^ 4'(tg)) + (w1 + m[d[1:0]])); end
  assign w1 = q[3:0] & d;
  assign w2 = p[1] | {4{tg}};
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000038(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(posedge clk) tg = ~tg;
  always @(posedge clk) rc <= rc + 1;
  always @(posedge clk) en <= d[2];
  wire m1 = dv ^ tg;
  wire [3:0] w1, w2;
  always @(posedge rc[1]) begin q[3:0] <= {rc,dv}; if (^(d + c)) a <= ((4'(tg) & c) | (w1 ^ w1)); p[1] <= (c & (q[5:2] ^ 4'(tg))); end
  always @(negedge m1) begin if (^(d | b)) b <= w2; if (^p[1]) q[7:4] <= ((d + d) & (w2 - w1)); end
  always @(posedge tg or negedge rst) begin p[0] <= ((w1 | m[a[1:0]]) + ({rc,dv} ^ 4'(tg))); m[1] <= ((w2 ^ {rc,dv}) | (a & b)); end //M
  always @(posedge rc[0] iff a[0]) begin if (^d) c = w2; c = ((c - b) ^ {rc,dv}); end
  assign w1 = p[0] ^ d;
  assign w2 = a - m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000039(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv;
  always @(posedge dv) tg = tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always_latch if (!clk) en = d[2];
  wire m1 = ~clk;
  wire [3:0] w1, w2;
  always @(negedge (dv ^ tg)) begin a <= (a - (m[a[1:0]] ^ d)); end
  logic [7:0] g; for (genvar i=0;i<2;i++) always @(posedge rc[0]) g[i*4 +: 4] <= a + 4'(i);
  always @(posedge (clk & en) iff d[3]) begin q[7:4] <= m[a[1:0]]; if (^(m[d[1:0]] ^ {rc,dv})) q[3:0] <= ((m[d[1:0]] | w1) ^ (m[d[1:0]] & q[5:2])); end
  always @(negedge (rc == 2)) m[d[3:2]] <= d;
  always @(posedge rc[0] iff a[0]) begin p[0] <= b; b <= w1; p[0] <= w1; if (^(4'(tg) + q[5:2])) b <= (({rc,dv} | {rc,dv}) & (b | c)); end
  always @(negedge clk) begin c <= ((m[a[1:0]] - m[d[1:0]]) & (b ^ d)); if (^(d + w1)) p[1] <= (({rc,dv} | d) - (p[0] ^ d)); c <= m[d[1:0]]; p[1] <= (({rc,dv} & p[0]) ^ (w1 + d)); end
  assign w1 = p[0] ^ d;
  assign w2 = p[1] | m[c[1:0]];
  assign o = {g, a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000040(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv;
  always @(posedge dv) tg = tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always @(negedge clk) en <= d[2] ^ tg;
  wire m1 = dv | rst;
  wire [3:0] w1, w2;
  always @(negedge rc[0] iff tg) begin q[7:4] <= d; end
  always @(posedge dv) begin q[3:0] <= (w1 ^ 4'(tg)); if (^m[a[1:0]]) a <= ((m[a[1:0]] + p[1]) + (q[5:2] ^ w1)); end
  always @(negedge (dv ^ tg)) begin b <= ((m[d[1:0]] - p[1]) ^ (a & c)); if (^a) p[1] <= ((w1 ^ d) & p[0]); p[0] <= ((b ^ m[a[1:0]]) | (c | a)); if (^(m[a[1:0]] ^ p[1])) b <= ((w1 & w1) ^ b); p[1] <= (p[1] - (d | w1)); if (^(d & q[5:2])) p[0] <= ((p[0] ^ c) ^ (d ^ c)); end
  always @(negedge rc[1] iff tg) m[d[3:2]] <= (w1 ^ c);
  always @(posedge rst) begin c <= a; c <= 4'(tg); end
  assign w1 = a & c;
  assign w2 = a ^ b;
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000041(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = dv ^ d[0];
  always @(negedge clk) tg <= tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  assign en = d[2];
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge (clk & en)) begin c <= ((w1 + w1) & a); a <= (({rc,dv} ^ w1) & q[5:2]); if (^(a - p[0])) q[3:0] <= ((b | d) ^ (d + w1)); c <= (a ^ ({rc,dv} - q[5:2])); a <= ((m[d[1:0]] | m[d[1:0]]) - w1); q[3:0] <= ((w1 ^ w1) - (c & d)); m[a[1:0]] <= (q[5:2] + (a ^ 4'(tg))); end //M
  always @(posedge dv) begin q[7:4] <= (p[0] | (q[5:2] - p[0])); end
  always @(negedge (dv ^ tg) iff d[3]) begin p[0] <= (c | d); p[1] <= ((m[d[1:0]] ^ w1) & (m[d[1:0]] & d)); end
  always @(posedge dv) begin if (^{rc,dv}) b <= ((a & w1) & w1); end
  assign w1 = q[3:0] ^ c;
  assign w2 = w1 ^ m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000042(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv & ~rst;
  always @(posedge clk) tg = tg ^ d[1];
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always_latch if (!clk) en = d[2];
  wire m1 = dv ^ tg;
  wire [3:0] w1, w2;
  always @(negedge (rc == 2)) begin p[0] <= w2; b <= ((w1 & q[5:2]) ^ w1); p[0] <= (d - (c | m[a[1:0]])); b <= {rc,dv}; end
  logic [7:0] g; for (genvar i=0;i<2;i++) always @(posedge (rc == 2)) g[i*4 +: 4] <= (c & (d - d)) + 4'(i);
  always @(negedge (clk & en) or negedge tg) begin if (^p[1]) a <= (m[a[1:0]] - c); c <= ((w1 - 4'(tg)) | m[d[1:0]]); a <= d; c <= ((c + p[1]) & (4'(tg) + c)); end
  always @(negedge rst or negedge tg) begin if (^(d ^ m[a[1:0]])) q[3:0] <= c; p[1] <= ((4'(tg) & d) ^ (w1 - p[1])); q[7:4] <= (4'(tg) + (b | q[5:2])); q[3:0] <= (p[0] + (w1 & w1)); p[1] <= w1; q[7:4] <= (p[0] & d); end
  always @(posedge m1) m[d[3:2]] <= w2;
  assign w1 = a & q[7:4];
  assign w2 = w1 - m[c[1:0]];
  assign o = {g, a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000043(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= dv ^ d[0];
  always @(negedge dv) tg = tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always_latch if (!clk) en = d[2];
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge rc[1]) begin p[0] <= ((a - m[d[1:0]]) & 4'(tg)); p[1] <= w1; q[3:0] <= p[0]; if (^d) p[0] <= w1; p[1] <= a; q[3:0] <= (q[5:2] | c); end
  always @(negedge clk) m[d[3:2]] <= w1;
  always @(posedge rc[1] iff a[0]) begin c <= ((d ^ a) + (b + q[5:2])); c <= m[d[1:0]]; end
  always @(posedge (rc == 2) or posedge rst) begin if (rst) begin b <= 0; q[7:4] <= 0; end else begin b <= ((m[d[1:0]] ^ w2) ^ (d + b)); q[7:4] <= (p[1] | (m[d[1:0]] - b)); end end
  always @(negedge tg or negedge rst) begin a <= (w1 + p[0]); end
  assign w1 = p[0] ^ c;
  assign w2 = a - b;
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000044(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv;
  always @(posedge clk) tg = ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always_latch if (!clk) en = d[2];
  wire m1 = dv | rst;
  wire [3:0] w1, w2;
  always @(negedge rc[1] or negedge rst) begin if (^({rc,dv} | d)) a <= d; if (^p[1]) q[3:0] <= p[1]; a <= {rc,dv}; if (^({rc,dv} + b)) q[3:0] <= m[d[1:0]]; end
  logic [7:0] g; for (genvar i=0;i<2;i++) always @(negedge rst) g[i*4 +: 4] <= 4'(tg) + 4'(i);
  always @(negedge rc[0] or negedge rst) begin b <= 4'(tg); b <= (4'(tg) | c); end
  always @(posedge m1 or negedge rst) begin c <= m[a[1:0]]; c <= ((b ^ c) ^ (4'(tg) + m[a[1:0]])); end
  always @(negedge rst) m[d[3:2]] <= ((p[1] - d) | (p[0] ^ a));
  always @(posedge clk iff a[0]) begin if (^(p[0] - q[5:2])) q[7:4] <= a; if (^w1) p[1] <= ((p[0] - a) + (w2 - w1)); p[0] <= m[a[1:0]]; end
  assign w1 = q[3:0] + c;
  assign w2 = w1 ^ b;
  assign o = {g, a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000045(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv & ~rst;
  always @(negedge clk) tg = tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always @(negedge clk) en <= d[2] ^ tg;
  wire m1 = dv ^ tg;
  wire [3:0] w1, w2;
  always @(negedge dv iff a[0]) m[d[3:2]] <= ({rc,dv} + (a ^ p[0]));
  always @(posedge tg) begin if (^w1) c <= w2; if (^a) b <= q[5:2]; c <= ((w1 - b) ^ w1); b <= ({rc,dv} ^ (b - w1)); end
  always @(posedge clk) begin if (^(c - w1)) p[1] <= b; p[0] <= ((w2 & w1) ^ ({rc,dv} - d)); q[3:0] <= (p[1] - (d + w2)); end
  logic [7:0] g; for (genvar i=0;i<2;i++) always @(posedge rc[0]) g[i*4 +: 4] <= ((w1 + m[a[1:0]]) | p[0]) + 4'(i);
  always @(negedge tg iff a[0]) begin q[7:4] <= a; a <= (p[1] & (m[d[1:0]] | w1)); end
  assign w1 = q[3:0] + d;
  assign w2 = w1 - {4{tg}};
  assign o = {g, a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000046(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(negedge dv) tg = tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always_latch if (!clk) en = d[2];
  wire m1 = dv | rst;
  wire [3:0] w1, w2;
  always @(negedge dv) m[d[3:2]] <= (m[d[1:0]] & (4'(tg) & m[a[1:0]]));
  always @(posedge rc[0]) begin q[3:0] <= w1; a <= ((m[a[1:0]] & p[1]) ^ m[a[1:0]]); if (^(p[0] + q[5:2])) p[1] <= ((c - p[1]) + d); end
  always @(posedge dv) begin p[0] <= (w1 - c); p[0] <= w1; end
  always @(posedge tg or negedge rst) begin c <= ((4'(tg) + w2) - w1); b <= 4'(tg); if (^w1) q[7:4] <= m[a[1:0]]; if (^(c - p[1])) c <= ((4'(tg) & w1) + (w1 ^ c)); if (^({rc,dv} | c)) b <= ((a & w1) ^ (d | w1)); q[7:4] <= ((4'(tg) & d) | q[5:2]); end
  assign w1 = p[0] ^ c;
  assign w2 = p[1] | {4{tg}};
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000047(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= dv ^ d[0];
  always @(negedge dv) tg <= ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(posedge clk) en <= d[2];
  wire m1 = en ? dv : tg;
  wire [3:0] w1, w2;
  logic [7:0] g; for (genvar i=0;i<2;i++) always @(posedge rc[1] iff en) g[i*4 +: 4] <= (w2 & (w2 | b)) + 4'(i);
  always @(negedge clk or posedge dv) begin if (^q[5:2]) b <= p[1]; end
  always @(posedge (dv ^ tg) or posedge dv) begin if (^a) q[3:0] <= (w1 | (m[d[1:0]] | d)); p[1] <= m[d[1:0]]; end
  always @(posedge (rc == 2)) m[d[3:2]] <= ((4'(tg) ^ w1) - (d | {rc,dv}));
  always @(negedge tg or negedge tg) begin a <= (w2 ^ (q[5:2] + w1)); q[7:4] <= p[1]; p[0] <= d; a <= b; q[7:4] <= ((b + w1) - w2); p[0] <= m[d[1:0]]; end
  always @(negedge tg or negedge tg) begin if (^({rc,dv} + 4'(tg))) c <= ((w1 - m[d[1:0]]) ^ p[0]); end
  assign w1 = q[3:0] & c;
  assign w2 = p[1] ^ {4{tg}};
  assign o = {g, a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000048(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv & ~rst;
  always @(posedge clk) tg <= ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(posedge clk) en <= d[2];
  wire m1 = en ? dv : tg;
  wire [3:0] w1, w2;
  always @(negedge rc[0]) m[d[3:2]] <= ((m[a[1:0]] & m[d[1:0]]) & q[5:2]);
  always @(negedge m1 or negedge rst) begin if (^(d & c)) q[3:0] <= ((w2 - w2) | (a | d)); q[3:0] <= ((w1 & m[a[1:0]]) ^ (q[5:2] + m[d[1:0]])); end
  always @(posedge (dv ^ tg)) begin if (^m[d[1:0]]) c <= ((m[a[1:0]] | m[d[1:0]]) - c); end
  always @(posedge (clk & en) or negedge rst) begin if (^(m[a[1:0]] & b)) a <= (w1 + (q[5:2] + b)); if (^b) b <= ((m[d[1:0]] + q[5:2]) | m[a[1:0]]); end
  always @(negedge rst) begin p[1] <= (c + d); if (^(4'(tg) | w1)) p[0] <= ((b + p[0]) | a); q[7:4] <= (p[1] + (w2 + m[d[1:0]])); p[1] <= a; if (^(a + w1)) p[0] <= a; if (^(p[0] | d)) q[7:4] <= w1; end
  assign w1 = p[0] & q[7:4];
  assign w2 = p[1] ^ m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000049(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(negedge dv) tg = ~tg;
  always @(posedge clk) rc <= rc + 1;
  always_latch if (!clk) en = d[2];
  wire m1 = ~clk;
  wire [3:0] w1, w2;
  always @(negedge (dv ^ tg)) begin p[1] <= c; p[1] <= ((p[1] ^ q[5:2]) | 4'(tg)); end
  always @(negedge rc[1] iff d[3]) begin a[d[1:0]] <= ^(p[0] & w1); b <= a; if (^m[d[1:0]]) q[3:0] <= (a & ({rc,dv} + p[1])); end
  always @(posedge rst) begin q[7:4] <= ((m[d[1:0]] ^ w1) & (w1 ^ {rc,dv})); p[0] <= (d ^ w1); if (^(c ^ d)) c <= w1; end
  always @(posedge rc[1] or negedge rst) m[d[3:2]] <= (d ^ (4'(tg) + p[0]));
  assign w1 = p[0] + d;
  assign w2 = w1 ^ m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000050(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(negedge clk) tg <= ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(negedge clk) en <= d[2] ^ tg;
  wire m1 = dv | rst;
  wire [3:0] w1, w2;
  always @(posedge (dv ^ tg) or posedge rst) m[d[3:2]] <= (c - w1);
  always @(posedge (rc == 2)) begin c <= ((4'(tg) | d) ^ (w1 & m[d[1:0]])); p[0] <= ((b & w1) - c); q[3:0] <= c; end
  always @(negedge dv) begin if (^(p[0] & w1)) b <= p[0]; end
  always @(negedge dv iff en) begin q[7:4] <= 4'(tg); p[1] <= d; if (^m[d[1:0]]) a <= ((w1 | m[d[1:0]]) - b); if (^(p[0] & p[1])) q[7:4] <= w1; p[1] <= q[5:2]; a <= ((d | b) ^ w1); end
  assign w1 = p[0] ^ p[1];
  assign w2 = p[1] | b;
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000051(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv;
  always @(posedge clk) tg = tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always @(posedge clk) en <= d[2];
  wire m1 = ~clk;
  wire [3:0] w1, w2;
  always @(negedge (rc == 2) or posedge rst) begin q[3:0] <= ((p[0] | a) ^ (d & p[1])); q[3:0] <= d; end
  always @(posedge (dv ^ tg) or posedge dv) begin p[1] <= ((d & p[0]) | 4'(tg)); end
  always @(negedge rst) begin p[0] <= d; q[7:4] <= w1; a <= ((a | p[1]) & (b - p[0])); end
  always @(posedge rc[0] iff tg) begin b <= (4'(tg) ^ a); c <= a; m[d[1:0]] <= {rc,dv}; end //M
  assign w1 = q[3:0] & d;
  assign w2 = a ^ {4{tg}};
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000053(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv;
  always @(negedge clk) tg = tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always @(negedge clk) en <= d[2] ^ tg;
  wire m1 = dv ^ tg;
  wire [3:0] w1, w2;
  always @(posedge rc[0]) begin a <= (d & (w1 ^ p[0])); if (^(m[d[1:0]] + p[1])) b <= (p[1] - (b + m[a[1:0]])); end
  always @(posedge (dv ^ tg) iff en) begin p[0] <= ((a | d) & b); p[1] <= ((w1 + 4'(tg)) ^ (m[d[1:0]] + d)); end
  always @(negedge tg or negedge rst) begin q[7:4] <= ((d ^ {rc,dv}) & a); c <= (m[d[1:0]] ^ (w1 | q[5:2])); q[7:4] <= ((m[a[1:0]] + p[1]) - (m[a[1:0]] | m[d[1:0]])); c <= w1; m[a[1:0]] <= ((b | c) & (d & m[a[1:0]])); end //M
  always @(posedge (dv ^ tg) or posedge rst) begin if (rst) begin q[3:0] <= 0; end else begin q[3:0] <= c; end end
  assign w1 = b ^ q[7:4];
  assign w2 = p[1] | m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000054(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv & ~rst;
  always @(negedge dv) tg = tg ^ d[1];
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(posedge clk) en <= d[2];
  wire m1 = en ? dv : tg;
  wire [3:0] w1, w2;
  always @(posedge rst or negedge tg) begin if (^a) p[0] <= ((m[a[1:0]] + m[a[1:0]]) + p[1]); if (^(w1 - a)) a <= ({rc,dv} - (b | 4'(tg))); end
  always @(posedge clk) begin q[3:0] <= ((4'(tg) - p[1]) + b); q[3:0] <= q[5:2]; end
  always @(posedge clk iff a[0]) begin b <= ((4'(tg) ^ m[a[1:0]]) ^ p[0]); end
  always @(negedge rc[1] or negedge tg) begin if (^({rc,dv} + w2)) p[1] <= (d ^ (c ^ p[0])); q[7:4] <= (m[d[1:0]] & m[a[1:0]]); if (^w2) c <= ((m[d[1:0]] + q[5:2]) | d); end
  always @(posedge (rc == 2)) m[d[3:2]] <= c;
  assign w1 = p[0] + p[1];
  assign w2 = p[1] - {4{tg}};
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000055(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv & ~rst;
  always @(negedge clk) tg = ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  assign en = d[2];
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge rc[1] iff en) begin p[1] = q[5:2]; end
  always @(posedge m1) begin if (^w1) q[3:0] <= ((a & a) & (m[d[1:0]] ^ b)); end
  always @(negedge rst iff d[3]) begin a <= ((d + p[1]) ^ (b ^ d)); if (^4'(tg)) q[7:4] <= ((c & c) ^ (c | b)); b <= m[d[1:0]]; a[2] <= ^(m[d[1:0]] + {rc,dv}); if (^(b | w1)) q[7:4] <= (q[5:2] - (c & w1)); b <= (4'(tg) | b); m[1] <= ((a & {rc,dv}) - d); end //M
  always @(negedge rc[0]) begin p[0] = ((p[0] | w1) | w1); c = ((c + p[1]) - w2); if (^(d & a)) p[0] = (p[1] | p[1]); if (^a) c = c; end
  assign w1 = a & p[1];
  assign w2 = p[1] | b;
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000057(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv & ~rst;
  always @(negedge dv) tg <= tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  assign en = d[2];
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge dv) begin if (^(m[a[1:0]] ^ {rc,dv})) p[1] <= ((d | w2) + p[1]); c[2] <= ^m[a[1:0]]; p[1] <= (w1 | (m[d[1:0]] - w1)); c <= ((d + d) & d); end
  always @(negedge rc[1]) m[d[3:2]] <= (w1 | (p[1] + {rc,dv}));
  always @(negedge rc[0]) begin p[0] <= c; a <= m[d[1:0]]; p[0] <= c; if (^w1) a <= w1; end
  always @(negedge rc[1]) begin if (^(d + b)) b <= (w1 - (w1 ^ w1)); q[7:4] <= (a ^ (q[5:2] | a)); if (^(m[a[1:0]] & p[1])) q[3:0] <= (c + (w2 & q[5:2])); end
  assign w1 = b + q[7:4];
  assign w2 = a | m[c[1:0]];
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000058(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv <= ~dv;
  always @(posedge dv) tg <= tg ^ d[1];
  always @(posedge clk) rc <= rc + 1;
  always @(negedge clk) en <= d[2] ^ tg;
  wire m1 = rc[1:0] == 1;
  wire [3:0] w1, w2;
  logic [7:0] g; for (genvar i=0;i<2;i++) always @(negedge (clk & en) or negedge tg) g[i*4 +: 4] <= {rc,dv} + 4'(i);
  always @(posedge dv iff d[3]) m[d[3:2]] <= b;
  always @(posedge dv iff d[3]) begin b[d[1:0]] <= ^(c & {rc,dv}); if (^(c - m[a[1:0]])) b <= (d + (m[d[1:0]] + {rc,dv})); end
  always @(negedge (rc == 2)) begin c <= p[0]; c <= q[5:2]; end
  always @(posedge clk) begin a <= ((c ^ w1) ^ (c ^ w1)); if (^(4'(tg) & {rc,dv})) q[7:4] <= (b ^ (p[0] + p[0])); q[3:0] <= b; a <= ((w2 & w1) - (b | p[0])); if (^(m[d[1:0]] - w1)) q[7:4] <= m[a[1:0]]; q[3:0] <= ((p[1] & d) ^ (m[d[1:0]] - d)); end
  always @(posedge (rc == 2)) begin p[1] <= ((p[1] + d) + d); p[0] <= w1; if (^m[a[1:0]]) p[1] <= {rc,dv}; p[0] <= ((b - w1) | (c | d)); end
  assign w1 = p[0] ^ p[1];
  assign w2 = p[1] - m[c[1:0]];
  assign o = {g, a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000059(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = dv ^ d[0];
  always @(posedge clk) tg <= tg ^ d[1];
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(posedge clk) en <= d[2];
  wire m1 = en ? dv : tg;
  wire [3:0] w1, w2;
  always @(posedge clk iff d[3]) m[d[3:2]] <= (p[0] | a);
  always @(posedge tg iff en) begin a <= ((q[5:2] ^ a) + q[5:2]); a <= p[0]; end
  logic [7:0] g; for (genvar i=0;i<2;i++) always @(negedge dv) g[i*4 +: 4] <= ((q[5:2] - w2) | w2) + 4'(i);
  always @(posedge (clk & en) iff tg) begin if (^(d | d)) q[7:4] <= ((d + m[a[1:0]]) - p[0]); end
  always @(negedge (clk & en)) begin p[1] <= (w1 - m[a[1:0]]); b <= ((c | 4'(tg)) | p[1]); end
  always @(posedge m1) begin q[3:0] <= ((w1 | 4'(tg)) | w1); p[0] <= w1; c[2] <= ^(w1 + b); q[3:0] <= ((4'(tg) + c) & (b + p[1])); p[0] <= {rc,dv}; if (^(w2 | d)) c <= ((d | a) | c); end
  assign w1 = a ^ p[1];
  assign w2 = w1 - b;
  assign o = {g, a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2 rst
module c736000060(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv;
  always @(negedge dv) tg <= ~tg;
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  assign en = d[2];
  wire m1 = dv & ~tg;
  wire [3:0] w1, w2;
  always @(posedge (clk & en)) begin q[7:4] <= m[d[1:0]]; c[2] <= ^(w2 ^ w1); end
  always @(posedge clk) m[d[3:2]] <= m[d[1:0]];
  always @(negedge (dv ^ tg)) begin p[0] <= ((4'(tg) + w1) ^ ({rc,dv} + c)); a <= m[d[1:0]]; q[3:0] <= {rc,dv}; if (^d) p[0] <= ((a + q[5:2]) ^ (w1 ^ m[d[1:0]])); if (^(d ^ c)) a <= {rc,dv}; if (^w1) q[3:0] <= q[5:2]; end
  always @(posedge dv) begin p[1] <= m[d[1:0]]; if (^p[0]) b <= ((a - {rc,dv}) - (w2 | {rc,dv})); p[1] <= a; b <= (d & (m[d[1:0]] ^ d)); end
  assign w1 = p[0] & c;
  assign w2 = p[1] - {4{tg}};
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

//C clk=2
module c736000061(input clk, rst, input [3:0] d, output [63:0] o);
  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;
  always @(posedge clk) dv = ~dv;
  always @(negedge dv) tg = tg ^ d[1];
  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];
  always @(posedge clk) en <= d[2];
  wire m1 = en ? dv : tg;
  wire [3:0] w1, w2;
  always @(posedge rc[0] iff en) begin q[3:0] <= w1; p[1] <= (b ^ {rc,dv}); if (^(c - a)) a <= (b + (d & {rc,dv})); end
  always @(posedge (rc == 2)) begin q[7:4] <= (c - m[a[1:0]]); m[1] <= {rc,dv}; end //M
  always @(negedge m1) begin c <= (q[5:2] - (d | d)); end
  always @(posedge (clk & en)) begin p[0] <= ((c ^ c) - (b + q[5:2])); b <= 4'(tg); p[0] <= p[0]; b <= d; end
  assign w1 = b + d;
  assign w2 = w1 - b;
  assign o = {a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg};
endmodule

module t(input  clk, input  rst_, input [3:0] d__3_0_, output [63:0] o0_o, output [63:0] o1_o, output [63:0] o2_o, output [63:0] o3_o, output [63:0] o4_o, output [63:0] o5_o, output [63:0] o6_o, output [63:0] o7_o, output [63:0] o8_o, output [63:0] o9_o, output [63:0] o10_o, output [63:0] o11_o, output [63:0] o12_o, output [63:0] o13_o, output [63:0] o14_o, output [63:0] o15_o, output [63:0] o16_o, output [63:0] o17_o, output [63:0] o18_o, output [63:0] o19_o, output [63:0] o20_o, output [63:0] o21_o, output [63:0] o22_o, output [63:0] o23_o, output [63:0] o24_o, output [63:0] o25_o, output [63:0] o26_o, output [63:0] o27_o, output [63:0] o28_o, output [63:0] o29_o, output [63:0] o30_o, output [63:0] o31_o, output [63:0] o32_o, output [63:0] o33_o, output [63:0] o34_o, output [63:0] o35_o, output [63:0] o36_o, output [63:0] o37_o, output [63:0] o38_o, output [63:0] o39_o, output [63:0] o40_o, output [63:0] o41_o, output [63:0] o42_o, output [63:0] o43_o, output [63:0] o44_o, output [63:0] o45_o, output [63:0] o46_o, output [63:0] o47_o);
 c736000000 u0(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o0_o));
 c736000001 u1(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o1_o));
 c736000004 u2(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o2_o));
 c736000005 u3(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o3_o));
 c736000006 u4(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o4_o));
 c736000008 u5(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o5_o));
 c736000009 u6(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o6_o));
 c736000010 u7(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o7_o));
 c736000012 u8(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o8_o));
 c736000014 u9(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o9_o));
 c736000015 u10(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o10_o));
 c736000017 u11(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o11_o));
 c736000018 u12(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o12_o));
 c736000021 u13(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o13_o));
 c736000022 u14(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o14_o));
 c736000023 u15(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o15_o));
 c736000024 u16(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o16_o));
 c736000026 u17(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o17_o));
 c736000027 u18(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o18_o));
 c736000028 u19(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o19_o));
 c736000031 u20(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o20_o));
 c736000032 u21(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o21_o));
 c736000033 u22(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o22_o));
 c736000034 u23(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o23_o));
 c736000036 u24(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o24_o));
 c736000037 u25(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o25_o));
 c736000038 u26(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o26_o));
 c736000039 u27(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o27_o));
 c736000040 u28(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o28_o));
 c736000041 u29(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o29_o));
 c736000042 u30(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o30_o));
 c736000043 u31(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o31_o));
 c736000044 u32(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o32_o));
 c736000045 u33(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o33_o));
 c736000046 u34(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o34_o));
 c736000047 u35(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o35_o));
 c736000048 u36(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o36_o));
 c736000049 u37(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o37_o));
 c736000050 u38(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o38_o));
 c736000051 u39(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o39_o));
 c736000053 u40(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o40_o));
 c736000054 u41(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o41_o));
 c736000055 u42(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o42_o));
 c736000057 u43(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o43_o));
 c736000058 u44(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o44_o));
 c736000059 u45(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o45_o));
 c736000060 u46(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o46_o));
 c736000061 u47(.clk(clk), .rst(rst_), .d(d__3_0_), .o(o47_o));
endmodule
