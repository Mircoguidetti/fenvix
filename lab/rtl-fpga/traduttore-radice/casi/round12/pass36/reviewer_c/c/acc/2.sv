module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [7:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [23:0] od2,
  output logic ov3,
  output logic [4:0] od3);
  logic [7:0] gq0; for (genvar g=0;g<4;g++) begin : cg0 logic l; wire gc; always_latch if (!clk) l = iv0 | te; assign gc = clk & l; always_ff @(posedge gc) gq0[g*2 +: 2] <= in0[g*2 +: 2] + 1; end
  logic [2:0] pv1; logic [2:0][7:0] pd1; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv1 <= 0; end else if (en2) pv1 <= pv1 << 1 | iv0; end always @(posedge clk) if (en2) pd1 <= {pd1[1:0], 8'(gq0)};
  wire [7:0] nmq1 = pd1[2];
  logic [4:0] a2 [4]; logic [4:0] b2 [4]; logic [19:0] ac2 [4]; logic signed [23:0] s2;
  for (genvar g=0;g<4;g++) begin : mac2 assign a2[g] = in0[(g*5) % 4 +: 5]; assign b2[g] = cfg[g%8 +: 5]; always @(posedge clk) if (~rst_n) ac2[g] <= 0; else begin ac2[g] <= cfg[15] ? '0 : ac2[g] + ($signed(a2[g]) * $signed({1'b0, b2[g]})); end end
  always_comb begin s2 = '0; for (int j=0;j<4;j++) s2 += ac2[j]; end
  logic [4:0] mk3; wire [4:0] rq3x = s2[4:0]; wire [4:0] hi3 = rq3x & mk3; wire [4:0] pk3 = |hi3 ? hi3 : rq3x; logic [4:0] gt3; assign gt3 = pk3 & (~pk3 + 1); always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk3 <= '1; else begin if ((|s2[1:0]) & |gt3) mk3 <= ~(gt3 | (gt3 - 1)); end
  assign ov0 = iv0; assign od0 = gq0;
  assign ov1 = pv1[2]; assign od1 = nmq1;
  assign ov2 = (|s2[1:0]); assign od2 = s2;
  assign ov3 = (|gt3); always_ff @(posedge clk) od3 <= gt3;
endmodule
