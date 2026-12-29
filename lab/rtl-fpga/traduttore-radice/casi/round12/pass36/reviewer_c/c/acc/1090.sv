module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [31:0] in0,
  input logic iv1,
  input logic signed [127:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [127:0] od0,
  output logic ov1,
  output logic [127:0] od1);
  logic [127:0] gq0; for (genvar g=0;g<4;g++) begin : cg0 logic l; wire gc; always @(*) if (~clk) l = iv1 | te; assign gc = clk & l; always_ff @(posedge gc) gq0[g*32 +: 32] <= in1[g*32 +: 32] + 1; end
  logic [4:0] mk1; wire [4:0] rq1x = in1[4:0]; wire [4:0] hi1 = rq1x & mk1; wire [4:0] pk1 = |hi1 ? hi1 : rq1x; logic [4:0] gt1; assign gt1 = pk1 & (~pk1 + 1); always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk1 <= '1; else begin if (iv1 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  logic [127:0] m2 [4];
  logic [1:0] wp2, rp2; logic [2:0] n2; wire full2 = n2 == 4; wire ne2 = n2 != 0; wire pu2 = iv1 & ~full2; wire po2 = en2 & ne2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp2 <= 0; else begin if (pu2) wp2 <= wp2 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp2 <= 0; else begin if (po2) rp2 <= rp2 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n2 <= '0; else begin n2 <= pu2 == po2 ? n2 : pu2 ? n2 + 1'b1 : n2 - 1'b1; end
  always @(posedge clk) if (pu2) m2[wp2] <= gq0;
  wire [127:0] nmq2 = m2[rp2];
  assign ov0 = iv1; assign od0 = gq0;
  assign ov1 = ne2; assign od1 = nmq2;
endmodule
