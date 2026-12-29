module m113_5 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t113(input logic clk, rst_n, v, input logic [3:0] c, input logic [7:0] be, input logic [7:0][3:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4, output logic [31:0] o5);
  logic [7:0][3:0] x1;
  logic [7:0][3:0] x2;
  logic [7:0][3:0] x3;
  logic [7:0][3:0] x4;
  logic [7:0][3:0] x5;
  logic [7:0][3:0] x6;
  logic [7:0][3:0] x7;
  function automatic logic [2:0] lz1(input logic [3:0] x); logic [2:0] r; r = 3'd4; for (int i=0;i<4;i++) if (x[i]) r = 3'(3-i); return r; endfunction
  for (genvar i=0;i<8;i++) begin : gx1 logic [2:0] n; assign n = lz1(ia[i]); always_comb begin x1[i] = ia[i] << n; x1[i][2:0] = x1[i][2:0] ^ n[2:0]; end end
  always_comb for (int i=0;i<8;i++) begin unique case (c[1:0]) 2'd0: x2[i] = 4'((5'(ia[i]) + 5'(x1[i])) >> 1); 2'd1: x2[i] = ia[i] >> x1[i][1:0]; 2'd2: x2[i] = ia[i] << x1[i][1:0]; default: x2[i] = 4'(ia[i] >>> x1[i][1:0]); endcase end
  assign x3 = {<<4{x1}};
  for (genvar i=0;i<8;i++) always_comb begin x4[i] = x1[i][3] ^ x3[i][0] ? {x1[i][2:0], x3[i][3]} : x3[i]; if (c[2]) x4[i] = 4'(($signed({1'b0,x1[i]}) - $signed({1'b0,x3[i]})) >>> 1); else if ((c[0] & ~c[3])) x4[i] = x4[i] ^ x3[i]; end
  m113_5 #(.W(4), .D(1)) ux5 [7:0] (.clk(clk), .en(be), .d(ib), .k(ia), .q(x5));
  always_ff @(posedge clk) begin for (int i=0;i<8;i++) if (be[i]) x7[i] <= ib[i]; end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
  assign o4 = x5;
  assign o5 = x7;
endmodule
