module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [71:0] in0,
  input logic iv1,
  input logic [71:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [23:0] od1);
  wire signed [71:0] x0 = in0; logic signed [15:0] y0; wire [3:0] sh0 = cfg[7:3];
  wire signed [71:0] z0 = (x0 >>> sh0) + $signed({1'b0, sh0 != 0 && x0[sh0 - 1]}); assign y0 = (&z0[71:15] | ~|z0[71:15]) ? z0[15:0] : {z0[71], {15{~z0[71]}}};
  logic [4:0] mk1; wire [4:0] rq1x = y0[4:0]; wire [4:0] hi1 = rq1x & mk1; wire [4:0] pk1 = |hi1 ? hi1 : rq1x; logic [4:0] gt1; always_comb begin gt1 = '0; for (int j=4;j>=0;j--) if (pk1[j]) gt1 = 5'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk1 <= '1; end else if (iv0 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  logic [3:0] a2 [4]; logic signed [3:0] b2 [4]; logic [19:0] ac2 [4]; logic signed [23:0] s2;
  for (genvar g=0;g<4;g++) begin : mac2 assign a2[g] = in1[(g*4) % 69 +: 4]; assign b2[g] = cfg[g%8 +: 4]; always @(posedge clk) begin if (iv1 & en1) ac2[g] <= cfg[15] ? '0 : ac2[g] - (20'(a2[g]) * b2[g]); if (!rst_n) ac2[g] <= '0; end end
  always_comb begin s2 = '0; for (int j=0;j<4;j++) s2 += ac2[j]; end
  assign ov0 = iv0; assign od0 = y0;
  assign ov1 = iv1; always_ff @(posedge clk) od1 <= s2;
endmodule
