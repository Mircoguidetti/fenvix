
module t157(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][15:0] ia, ib, output logic [63:0] o0, output logic [63:0] o1, output logic [63:0] o2);
  logic [15:0][63:0] m1;
  logic [3:0] wa2;
  logic [3:0] ra3;
  logic [3:0][15:0] x4;
  logic [3:0][15:0] x5;
  logic [2:0] sy6;
  logic tg7;
  logic [3:0][15:0] h8;
  logic [3:0][15:0] x9;
  typedef struct packed {logic [1:0] i; logic [15:0] d; logic v;} ty_10;
  ty_10 st11 [4];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa2 <= '0; ra3 <= '0; end else begin if (v) begin wa2 <= wa2 + 1'b1; end if (c[0]) begin ra3 <= ra3 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<4;i++) if (be[i]) m1[wa2][i*16+:16] <= ia[i];
  assign x4 = (v && wa2 == ra3) ? ib : m1[ra3];
  always_ff @(posedge clk) if (v) begin tg7 <= ~tg7; h8 <= x4; end
  always_ff @(posedge clk2) begin sy6 <= {sy6[1:0], tg7}; if (sy6[2]^sy6[1]) x5 <= h8; end
  for (genvar i=0;i<4;i++) assign st11[i] = '{i:2'(3-i), d:ia[i], v:be[i]};
  always_comb begin x9 = ia; for (int i=0;i<4;i++) if (st11[i].v) x9[st11[i].i] = st11[i].d; end
  assign o0 = x4;
  assign o1 = x5;
  assign o2 = x9;
endmodule
