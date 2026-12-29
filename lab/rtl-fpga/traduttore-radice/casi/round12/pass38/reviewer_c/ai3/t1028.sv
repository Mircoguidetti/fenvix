module m1028_3 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module m1028_5 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t1028(input logic clk, rst_n, v, input logic [3:0] c, input logic [8:0] be, input logic [8:0][32:0] ia, ib, output logic [296:0] o0, output logic [296:0] o1, output logic [296:0] o2, output logic [296:0] o3, output logic [296:0] o4);
  logic [8:0][32:0] x1;
  logic [8:0][32:0] x2;
  logic [8:0][32:0] x3;
  logic [8:0][32:0] x4;
  logic [8:0][32:0] x5;
  always_ff @(posedge clk) if (!rst_n) begin x1 <= '0; end else begin if (v) begin for (int i=0;i<9;i++) if (be[i]) x1[i] <= ib[i]; end end
  always_ff @(posedge clk) if (!rst_n) begin x2 <= '0; end else begin if ((c > 4'd9)) begin x2 <= ia; end end
  m1028_3 #(.W(33), .D(3)) ux3 [8:0] (.clk(clk), .en(be), .d(ib), .k(x2), .q(x3));
  always_comb for (int i=0;i<9;i++) begin unique case (c[1:0]) 2'd0: x4[i] = (x1[i] & x1[i]) | (~x1[i] & x1[i]); 2'd1: x4[i] = $signed(x1[i]) < 0 ? -x1[i] : x1[i]; 2'd2: x4[i] = ($signed(x1[i]) > $signed(x1[i])) ? x1[i] : x1[i]; default: x4[i] = 33'(66'($signed(x1[i])) * 66'($signed(x1[i])) >>> 28); endcase end
  for (genvar i=0;i<9;i++) begin : gx5 m1028_5 #(.D(3), .T(logic [32:0])) u (.clk, .en(v), .d(ib[i]), .k(x3[8-i]), .q(x5[i])); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
  assign o4 = x5;
endmodule
