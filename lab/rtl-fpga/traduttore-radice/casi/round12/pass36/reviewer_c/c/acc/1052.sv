module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [7:0] in0,
  input logic iv1,
  input logic [63:0] in1,
  input logic iv2,
  input logic signed [23:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [4:0] od1,
  output logic ov2,
  output logic [63:0] od2,
  output logic ov3,
  output logic [63:0] od3);
  logic [63:0] gq0; for (genvar g=0;g<4;g++) begin : cg0 logic l; wire gc; always @(*) if (~ckb) l = iv1 | te; assign gc = ckb & l; always_ff @(posedge gc) gq0[g*16 +: 16] <= in1[g*16 +: 16] ^ gq0[g*16 +: 16]; end
  logic [4:0] mk1; wire [4:0] rq1x = gq0[4:0]; wire [4:0] hi1 = rq1x & mk1; wire [4:0] pk1 = |hi1 ? hi1 : rq1x; logic [4:0] gt1; always_comb begin gt1 = '0; for (int j=4;j>=0;j--) if (pk1[j]) gt1 = 5'(1) << j; end always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin mk1 <= '1; end else if (iv1 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  logic tg2; logic [2:0] sy2; logic [63:0] hd2, cq2; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if (iv1) tg2 <= ~tg2; end always @(posedge ckb) if (iv1) hd2 <= gq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  logic [6:0] lz3; logic [63:0] nn3; wire [63:0] nx3 = gq0[63:0]; always_comb begin lz3 = 64; for (int j=0;j<64;j++) if (nx3[j]) lz3 = 63-j; end assign nn3 = nx3 << lz3 >> cfg[1:0];
  assign ov0 = iv1; assign od0 = gq0;
  assign ov1 = (|gt1); always_ff @(posedge ckb) od1 <= gt1;
  assign ov2 = iv1; always_ff @(posedge ckb) od2 <= nn3;
  assign ov3 = iv1; assign od3 = nn3;
endmodule
