module m120_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t120(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][15:0] ia, ib, output logic [47:0] o0, output logic [47:0] o1, output logic [47:0] o2, output logic [47:0] o3, output logic [47:0] o4, output logic [47:0] o5, output logic [47:0] o6);
  logic [2:0][15:0] x1;
  logic [3:0][47:0] m2;
  logic [1:0] wa3;
  logic [1:0] ra4;
  logic [2:0][15:0] x5;
  logic [2:0][15:0] x6;
  logic [2:0][15:0] x7;
  logic [2:0][15:0] x8;
  typedef struct packed {logic [1:0] i; logic [15:0] d; logic v;} ty_9;
  ty_9 st10 [3];
  logic [2:0][15:0] x11;
  logic [2:0][15:0] x12;
  logic [2:0][15:0] x13;
  logic [2:0][15:0] x14;
  for (genvar i=0;i<3;i++) begin : gx1 m120_1 #(.D(1), .T(logic [15:0])) u (.clk, .en(v), .d(ib[i]), .k(ia[2-i]), .q(x1[i])); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa3 <= '0; ra4 <= '0; end else begin if (v) begin wa3 <= wa3 + 1'b1; end if (c[2]) begin ra4 <= ra4 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<3;i++) if (be[i]) m2[wa3][i*16+:16] <= x1[i];
  always_ff @(posedge clk) x5 <= m2[ra4];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x6 <= '0; end else begin if ((|c[3:1])) begin x6 <= x1; end end
  always_comb for (int i=0;i<3;i++) begin unique case (c[1:0]) 2'd0: x7[i] = x5[i] + ia[i]; 2'd1: x7[i] = 16'($countones(x5[i])) + ia[i]; 2'd2: x7[i] = (x5[i] & ia[i]) | (~x5[i] & ia[i]); default: x7[i] = x5[i] << ia[i][3:0]; endcase end
  for (genvar i=0;i<3;i++) assign st10[i] = '{i:2'(2-i), d:x5[i], v:be[i]};
  always_comb begin x8 = x5; for (int i=0;i<3;i++) if (st10[i].v) x8[st10[i].i] = st10[i].d; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x12 <= '0; end else begin if (v) begin x12 <= x7; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x14 <= '0; end else begin if (v) begin x14 <= x8; end end
  assign o0 = x1;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x7;
  assign o4 = x8;
  assign o5 = x12;
  assign o6 = x14;
endmodule
