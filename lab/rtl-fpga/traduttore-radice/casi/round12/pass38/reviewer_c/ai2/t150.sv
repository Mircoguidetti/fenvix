module m150_18 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t150(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4, output logic [31:0] o5);
  logic signed [18:0] s1;
  logic [3:0][7:0] x2;
  logic signed [18:0] t3 [0:6];
  logic signed [22:0] acc4;
  logic signed [22:0] r5;
  logic [3:0][7:0] x6;
  typedef struct packed {logic [1:0] i; logic [7:0] d; logic v;} ty_7;
  ty_7 st8 [4];
  logic [18:0] s9;
  logic [3:0][7:0] x10;
  logic [18:0] t11 [0:6];
  logic [22:0] acc12;
  logic [22:0] r13;
  logic [3:0][7:0] x14;
  logic [3:0][7:0] x15;
  logic [3:0] ptr16;
  logic [3:0] gnt17;
  logic [3:0][7:0] x18;
  for (genvar i=0;i<4;i++) assign t3[3+i] = $signed(ib[i]) * $signed(ib[i]);
  for (genvar i=0;i<3;i++) assign t3[i] = t3[2*i+1] + t3[2*i+2];
  assign s1 = t3[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc4 <= '0; end else begin if (v) begin acc4 <= c[2] ? 23'(s1) : acc4 + s1; end end
  assign r5 = (acc4 + 23'sd64) >>> 7;
  always_comb for (int i=0;i<4;i++) if (r5 > 23'sd127) x2[i] = 8'(23'sd127); else if (r5 < -23'sd128) x2[i] = {1'b1,{7{1'b0}}}; else x2[i] = 8'(r5) ^ ib[i];
  for (genvar i=0;i<4;i++) assign st8[i] = '{i:2'(3-i), d:ia[i], v:be[i]};
  always_comb begin x6 = ib; for (int i=0;i<4;i++) if (st8[i].v) x6[st8[i].i] = st8[i].d; end
  for (genvar i=0;i<4;i++) assign t11[3+i] = ia[i] * x6[i];
  for (genvar i=0;i<3;i++) assign t11[i] = t11[2*i+1] + t11[2*i+2];
  assign s9 = t11[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc12 <= '0; end else begin if (v) begin acc12 <= (c[0] & ~c[3]) ? 23'(s9) : acc12 + s9; end end
  assign r13 = (acc12 + 23'd2) >> 2;
  always_comb for (int i=0;i<4;i++) if (r13 > 23'd255) x10[i] = 8'(23'd255); else x10[i] = 8'(r13) ^ ia[i];
  always_comb for (int i=0;i<4;i++) begin unique case (c[1:0]) 2'd0: x14[i] = x2[i] < 0 ? -x2[i] : x2[i]; 2'd1: x14[i] = 8'(16'(x2[i]) * 16'(x6[i]) >>> 4); 2'd2: x14[i] = 8'((9'(x2[i]) + 9'(x6[i])) >> 1); default: x14[i] = 8'(($signed({1'b0,x2[i]}) - $signed({1'b0,x6[i]})) >>> 1); endcase end
  assign gnt17 = |(be & ptr16) ? (be & ptr16) & -(be & ptr16) : be & -be;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr16 <= '1; end else begin if (v & |gnt17) ptr16 <= ~((gnt17 - 1'b1) | gnt17); end
  always_comb begin x15 = '0; for (int i=0;i<4;i++) x15[0] |= x10[i] & {8{gnt17[i]}}; x15[1] ^= 8'(gnt17); end
  for (genvar i=0;i<4;i++) begin : gx18 m150_18 #(.D(2), .T(logic signed [7:0])) u (.clk, .en(v), .d(x10[i]), .k(x15[3-i]), .q(x18[i])); end
  assign o0 = x2;
  assign o1 = x6;
  assign o2 = x10;
  assign o3 = x14;
  assign o4 = x15;
  assign o5 = x18;
endmodule
