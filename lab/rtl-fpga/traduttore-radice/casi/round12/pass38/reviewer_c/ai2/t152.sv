
module t152(input logic clk, rst_n, v, input logic [3:0] c, input logic [7:0] be, input logic [7:0][11:0] ia, ib, output logic [95:0] o0, output logic [95:0] o1, output logic [95:0] o2, output logic [95:0] o3);
  logic [7:0][11:0] x1;
  logic [7:0][11:0] x2;
  logic [7:0][11:0] x3;
  logic gck4;
  logic lat5;
  logic [7:0][11:0] x6;
  logic [7:0][11:0] x7;
  typedef struct packed {logic [2:0] i; logic [11:0] d; logic v;} ty_8;
  ty_8 st9 [8];
  for (genvar i=0;i<8;i++) always_comb begin x1[i] = ia[i][11] ^ ia[i][0] ? {ia[i][10:0], ia[i][11]} : ia[i]; if (c[1]) x1[i] = 12'((13'(ia[i]) + 13'(ia[i])) >> 1); else if (c[1]) x1[i] = x1[i] ^ ia[i]; end
  always_latch if (!clk) lat5 = v & (|c[3:1]) | c[3];
  assign gck4 = clk & lat5;
  always_ff @(posedge gck4 or negedge rst_n) if (!rst_n) begin x3 <= '0; end else begin x3 <= x1; end
  for (genvar i=0;i<8;i++) always_comb begin x6[i] = (ib[i] == x3[i]) ? '1 : ib[i] ^ x3[i]; if ((|c[3:1])) x6[i] = 12'(ib[i] >>> x3[i][3:0]); else if ((c > 4'd9)) x6[i] = x6[i] ^ x3[i]; end
  for (genvar i=0;i<8;i++) assign st9[i] = '{i:3'(7-i), d:x1[i], v:be[i]};
  always_comb begin x7 = x3; for (int i=0;i<8;i++) if (st9[i].v) x7[st9[i].i] = st9[i].d; end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x6;
  assign o3 = x7;
endmodule
