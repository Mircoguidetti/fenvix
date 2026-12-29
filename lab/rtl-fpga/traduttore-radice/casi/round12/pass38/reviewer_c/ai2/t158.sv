module m158_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t158(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][7:0] ia, ib, output logic [15:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [15:0] o3, output logic [15:0] o4);
  logic [1:0][7:0] x1;
  logic [1:0][7:0] x2;
  logic [1:0][7:0] x3;
  logic [17:0] s4;
  logic [1:0][7:0] x5;
  logic [17:0] t6 [0:2];
  logic [21:0] acc7;
  logic [21:0] r8;
  logic [1:0][7:0] x9;
  m158_1 #(.W(8), .D(1)) ux1 [1:0] (.clk(clk), .en(be), .d(ib), .k(ia), .q(x1));
  for (genvar i=0;i<2;i++) always_comb begin x2[i] = ib[i] - x1[i]; if ((c[0] & ~c[3])) x2[i] = 8'(ib[i] * x1[i]); else if ((c > 4'd9)) x2[i] = x2[i] ^ x1[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3 <= '0; end else begin for (int i=0;i<2;i++) if (be[i]) x3[i] <= ib[i]; end
  for (genvar i=0;i<2;i++) assign t6[1+i] = x2[i] * x3[i];
  for (genvar i=0;i<1;i++) assign t6[i] = t6[2*i+1] + t6[2*i+2];
  assign s4 = t6[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc7 <= '0; end else begin acc7 <= (|c[3:1]) ? 22'(s4) : acc7 + s4; end
  assign r8 = (acc7 + 22'd16) >> 5;
  always_comb for (int i=0;i<2;i++) if (r8 > 22'd255) x5[i] = 8'(22'd255); else x5[i] = 8'(r8) ^ x2[i];
  function automatic logic [3:0] lz9(input logic [7:0] x); logic [3:0] r; r = 4'd8; for (int i=0;i<8;i++) if (x[i]) r = 4'(7-i); return r; endfunction
  for (genvar i=0;i<2;i++) begin : gx9 logic [3:0] n; assign n = lz9(ib[i]); always_comb begin x9[i] = ib[i] << n; x9[i][3:0] = x9[i][3:0] ^ n[3:0]; end end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x5;
  assign o4 = x9;
endmodule
