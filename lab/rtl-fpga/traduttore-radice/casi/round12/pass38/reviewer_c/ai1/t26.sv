module m26_9 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st always_ff @(posedge clk) if (en) s[j+1] <= s[j] ^ d; end assign q = s[D];
endmodule
module t26(input logic clk, rst_n, v, input logic [3:0] c, input logic [7:0] be, input logic [7:0][7:0] ia, ib, output logic [63:0] o0, output logic [63:0] o1, output logic [63:0] o2, output logic [63:0] o3, output logic [63:0] o4, output logic [63:0] o5, output logic [63:0] o6);
  logic [7:0][7:0] x1;
  logic [7:0][7:0] x2;
  logic [7:0][7:0] x3;
  logic [7:0][7:0] x4;
  logic [3:0][63:0] m5;
  logic [1:0] wa6;
  logic [1:0] ra7;
  logic [7:0][7:0] x8;
  logic [7:0][7:0] x9;
  logic [7:0][7:0] x10;
  logic [7:0][7:0] x11;
  logic [7:0][7:0] x12;
  always_comb for (int i=0;i<8;i++) begin unique case (c[1:0]) 2'd0: x1[i] = 8'($countones(ib[i])) + ib[i]; 2'd1: x1[i] = 8'(ib[i] * ib[i]); 2'd2: x1[i] = 8'(16'(ib[i]) * 16'(ib[i]) >>> 3); default: x1[i] = ib[i] << ib[i][2:0]; endcase end
  for (genvar i=0;i<8;i++) begin : gx3 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3[i] <= 8'(i); end else begin if (be[i]) begin x3[i] <= x1[i] + 8'(i); end end end
  always_comb for (int i=0;i<8;i++) begin unique case (c[1:0]) 2'd0: x4[i] = x1[i][7] ^ x3[i][0] ? {x1[i][6:0], x3[i][7]} : x3[i]; 2'd1: x4[i] = 8'($countones(x1[i])) + x3[i]; 2'd2: x4[i] = ^x1[i] ? x3[i] : ~x1[i]; default: x4[i] = x1[i] << x3[i][2:0]; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa6 <= '0; ra7 <= '0; end else begin if (v) begin wa6 <= wa6 + 1'b1; end if (c[2]) begin ra7 <= ra7 + 1'b1; end end
  always_ff @(posedge clk) if (v) m5[wa6] <= ia ^ x1;
  assign x8 = m5[ra7];
  for (genvar i=0;i<8;i++) begin : gx9 m26_9 #(.D(2), .T(logic signed [7:0])) u (.clk, .en(v), .d(x3[i]), .k(x4[7-i]), .q(x9[i])); end
  for (genvar i=0;i<8;i++) begin : gx11 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x11[i] <= 8'(i); end else begin if (be[i]) begin x11[i] <= x4[i] + 8'(i); end end end
  for (genvar i=0;i<8;i++) begin : gx12 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x12[i] <= 8'(i); end else begin if (be[i]) begin x12[i] <= ia[i] + 8'(i); end end end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x4;
  assign o3 = x8;
  assign o4 = x9;
  assign o5 = x11;
  assign o6 = x12;
endmodule
