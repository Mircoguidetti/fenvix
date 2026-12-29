module m1044_9 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t1044(input logic clk, rst_n, v, input logic [3:0] c, input logic [5:0] be, input logic [5:0][8:0] ia, ib, output logic [53:0] o0, output logic [53:0] o1, output logic [53:0] o2, output logic [53:0] o3, output logic [53:0] o4, output logic [53:0] o5);
  logic [5:0][8:0] x1;
  logic [5:0][8:0] x2;
  logic gck3;
  logic lat4;
  logic [5:0][8:0] x5;
  logic [5:0][8:0] x6;
  logic [5:0][8:0] x7;
  logic [5:0][8:0] x8;
  logic [5:0][8:0] x9;
  logic [53:0] m10 [12];
  logic [3:0] wa11;
  logic [3:0] ra12;
  logic [5:0][8:0] x13;
  always_latch if (!clk) lat4 = v & c[1] | c[3];
  assign gck3 = clk & lat4;
  always_ff @(posedge gck3) if (!rst_n) begin x2 <= '0; end else begin x2 <= ib; end
  function automatic logic [3:0] lz5(input logic [8:0] x); logic [3:0] r; r = 4'd9; for (int i=0;i<9;i++) if (x[i]) r = 4'(8-i); return r; endfunction
  for (genvar i=0;i<6;i++) begin : gx5 logic [3:0] n; assign n = lz5(ib[i]); always_comb begin x5[i] = ib[i] << n; x5[i][3:0] = x5[i][3:0] ^ n[3:0]; end end
  always_comb for (int i=0;i<6;i++) begin unique case (c[1:0]) 2'd0: x6[i] = 9'($countones(ib[i])) + x5[i]; 2'd1: x6[i] = 9'(($signed({1'b0,ib[i]}) - $signed({1'b0,x5[i]})) >>> 1); 2'd2: x6[i] = ib[i] >> x5[i][3:0]; default: x6[i] = (ib[i] > x5[i]) ? ib[i] : x5[i]; endcase end
  always_ff @(posedge clk) if (!rst_n) begin x8 <= '0; end else begin x8 <= x6; end
  m1044_9 #(.W(9), .D(2)) ux9 [5:0] (.clk(clk), .en(be), .d(ia), .k(ib), .q(x9));
  always_ff @(posedge clk) if (!rst_n) begin wa11 <= '0; ra12 <= '0; end else begin if (v) begin wa11 <= wa11 == 4'd11 ? '0 : wa11 + 1'b1; end if ((c[0] & ~c[3])) begin ra12 <= ra12 == 4'd11 ? '0 : ra12 + 1'b1; end end
  always_ff @(posedge clk) if (v) m10[wa11] <= ia ^ x2;
  always_ff @(posedge clk) x13 <= m10[ra12];
  assign o0 = x2;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x8;
  assign o4 = x9;
  assign o5 = x13;
endmodule
