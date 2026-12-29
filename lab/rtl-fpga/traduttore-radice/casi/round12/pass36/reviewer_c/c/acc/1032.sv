module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [39:0] in0,
  input logic iv1,
  input logic signed [15:0] in1,
  input logic iv2,
  input logic signed [15:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [39:0] od0,
  output logic ov1,
  output logic [51:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3);
  logic [39:0] gq0; for (genvar g=0;g<2;g++) begin : cg0 logic l; wire gc; always @(*) if (~clk) l = iv0 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq0[g*20 +: 20] <= g; else gq0[g*20 +: 20] <= in0[g*20 +: 20] ^ gq0[g*20 +: 20]; end
  logic [7:0] a1 [2]; logic [7:0] b1 [2]; logic [47:0] ac1 [2]; logic signed [51:0] s1;
  for (genvar g=0;g<2;g++) begin : mac1 assign a1[g] = gq0[(g*8) % 33 +: 8]; assign b1[g] = cfg[g%8 +: 8]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac1[g] <= 0; end else if (iv0) ac1[g] <= cfg[15] ? '0 : ac1[g] - (a1[g] * b1[g]); end end
  always_comb begin s1 = '0; for (int j=0;j<2;j++) s1 += ac1[j]; end
  logic [1:0][15:0] m2;
  logic [0:0] wp2, rp2; logic [1:0] n2; wire full2 = n2 == 2; wire ne2 = n2 != 0; wire pu2 = iv2 & ~full2; wire po2 = en2 & ne2;
  always @(posedge clk) if (~rst_n) wp2 <= 0; else begin if (pu2) wp2 <= wp2 + 1; end
  always @(posedge clk) if (~rst_n) rp2 <= 0; else begin if (po2) rp2 <= rp2 + 1; end
  always @(posedge clk) if (~rst_n) n2 <= '0; else begin n2 <= n2 + pu2 - po2; end
  always @(posedge clk) if (pu2) m2[wp2] <= in2;
  wire [15:0] nmq2 = m2[rp2];
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= gq0;
  assign ov1 = (|s1[1:0]); always_ff @(posedge clk) od1 <= s1;
  assign ov2 = ne2; assign od2 = nmq2;
  assign ov3 = ne2; always_ff @(posedge clk) od3 <= nmq2;
endmodule
