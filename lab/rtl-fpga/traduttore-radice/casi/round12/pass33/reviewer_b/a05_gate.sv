module icg(input ck, en, te, output gck); reg l; always @(ck or en or te) if (!ck) l = en | te; assign gck = ck & l; endmodule
module t(input clk, rstn, te, input [3:0] en, input [15:0] d, output reg [15:0] a, b, output reg [15:0] s, output reg [7:0] n);
  wire g0, g1; icg i0(clk, en[0], te, g0); icg i1(clk, |en[3:1], te, g1);
  reg r1, r2; always @(posedge clk or negedge rstn) if (!rstn) {r2, r1} <= 0; else {r2, r1} <= {r1, 1'b1};
  always @(posedge g0 or negedge r2) if (!r2) a <= 16'h1234; else a <= a + d;
  always @(posedge g1 or negedge r2) if (!r2) b <= 0; else if (en[2]) b <= a ^ d; else b <= {b[14:0], b[15] ^ b[13]};
  always @(posedge clk) if (!r2) s <= 0; else s <= $signed(a) > $signed(b) ? a - b : b - a;
  always @(negedge clk or negedge rstn) if (~rstn) n <= 0; else n <= n + g0 + g1 + 1;
endmodule
