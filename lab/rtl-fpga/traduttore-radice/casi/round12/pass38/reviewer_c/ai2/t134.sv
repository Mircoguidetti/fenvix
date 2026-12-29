module m134_12 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t134(input logic clk, rst_n, v, input logic [3:0] c, input logic [4:0] be, input logic [4:0][11:0] ia, ib, output logic [59:0] o0, output logic [59:0] o1, output logic [59:0] o2, output logic [59:0] o3, output logic [59:0] o4, output logic [59:0] o5, output logic [59:0] o6);
  logic [4:0][11:0] x1;
  logic [4:0][11:0] x2;
  logic gck3;
  logic lat4;
  logic [4:0][11:0] x5;
  logic [4:0][11:0] x6;
  logic [4:0][11:0] x7;
  logic [4:0][11:0] x8;
  logic [4:0][11:0] x9;
  logic gck10;
  logic lat11;
  logic [4:0][11:0] x12;
  logic [4:0][11:0] x13;
  logic [4:0][11:0] x14;
  always_latch if (!clk) lat4 = v & (c[0] & ~c[3]) | c[3];
  assign gck3 = clk & lat4;
  always_ff @(posedge gck3 or negedge rst_n) if (!rst_n) begin x2 <= '0; end else begin x2 <= ia; end
  for (genvar i=0;i<5;i++) begin : gx5 assign x5[i] = (c > 4'd9) ? (ia[i] == ib[i]) ? '1 : ia[i] ^ ib[i] : ((|c[3:1]) ? ia[i] + ib[i] : ia[i] - ib[i]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x7 <= '0; end else begin for (int i=0;i<5;i++) if (be[i]) x7[i] <= x5[i]; end
  always_latch if (!clk) lat11 = v & c[2] | c[3];
  assign gck10 = clk & lat11;
  always_ff @(posedge gck10 or negedge rst_n) if (!rst_n) begin x9 <= '0; end else begin x9 <= x5; end
  for (genvar i=0;i<5;i++) begin : gx12 m134_12 #(.D(3), .T(logic signed [11:0])) u (.clk, .en(v), .d(ib[i]), .k(x2[4-i]), .q(x12[i])); end
  function automatic logic [3:0] lz13(input logic [11:0] x); logic [3:0] r; r = '0; for (int i=11;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<5;i++) begin : gx13 logic [3:0] n; assign n = lz13(x2[i]); always_comb begin x13[i] = x2[i] << n; x13[i][3:0] = x13[i][3:0] ^ n[3:0]; end end
  always_comb for (int i=0;i<5;i++) begin unique case (c[1:0]) 2'd0: x14[i] = 12'($signed(x12[i]) * $signed(x5[i])); 2'd1: x14[i] = ^x12[i] ? x5[i] : ~x12[i]; 2'd2: x14[i] = ($signed(x12[i]) > $signed(x5[i])) ? x12[i] : x5[i]; default: x14[i] = x12[i] - x5[i]; endcase end
  assign o0 = x2;
  assign o1 = x5;
  assign o2 = x7;
  assign o3 = x9;
  assign o4 = x12;
  assign o5 = x13;
  assign o6 = x14;
endmodule
