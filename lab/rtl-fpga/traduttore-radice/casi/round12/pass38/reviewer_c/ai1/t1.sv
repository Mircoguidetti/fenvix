module m1_11 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t1(input logic clk, rst_n, v, input logic [3:0] c, input logic [4:0] be, input logic [4:0][7:0] ia, ib, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5);
  logic [4:0][7:0] x1;
  logic [4:0] ptr2;
  logic [4:0] gnt3;
  logic [4:0][7:0] x4;
  logic [4:0][7:0] x5;
  logic [4:0][7:0] x6;
  logic [4:0][7:0] x7;
  logic gck8;
  logic lat9;
  logic [4:0][7:0] x10;
  logic [4:0][7:0] x11;
  assign gnt3 = |(be & ptr2) ? (be & ptr2) & -(be & ptr2) : be & -be;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr2 <= '1; end else begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<5;i++) x1[0] |= ib[i] & {8{gnt3[i]}}; x1[1] ^= 8'(gnt3); end
  for (genvar i=0;i<5;i++) begin : gx4 assign x4[i] = c[1] ? (ia[i] == ia[i]) ? '1 : ia[i] ^ ia[i] : ((|c[3:1]) ? ia[i] >> ia[i][2:0] : 8'(16'($signed(ia[i])) * 16'($signed(ia[i])) >>> 1)); end
  always_comb for (int i=0;i<5;i++) begin unique case (c[1:0]) 2'd0: x5[i] = ^x4[i] ? ib[i] : ~x4[i]; 2'd1: x5[i] = 8'(($signed({1'b0,x4[i]}) - $signed({1'b0,ib[i]})) >>> 1); 2'd2: x5[i] = 8'($signed(x4[i]) * $signed(ib[i])); default: x5[i] = x4[i] << ib[i][2:0]; endcase end
  always_latch if (!clk) lat9 = v & (c[0] & ~c[3]) | c[3];
  assign gck8 = clk & lat9;
  always_ff @(posedge gck8 or negedge rst_n) if (!rst_n) begin x7 <= '0; end else begin x7 <= ia; end
  function automatic logic [3:0] lz10(input logic [7:0] x); logic [3:0] r; r = 4'd8; for (int i=0;i<8;i++) if (x[i]) r = 4'(7-i); return r; endfunction
  for (genvar i=0;i<5;i++) begin : gx10 logic [3:0] n; assign n = lz10(ia[i]); always_comb begin x10[i] = ia[i] << n; x10[i][3:0] = x10[i][3:0] ^ n[3:0]; end end
  m1_11 #(.W(8), .D(2)) ux11 [4:0] (.clk(clk), .en(be), .d(ia), .k(x5), .q(x11));
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x7;
  assign o4 = x10;
  assign o5 = x11;
endmodule
