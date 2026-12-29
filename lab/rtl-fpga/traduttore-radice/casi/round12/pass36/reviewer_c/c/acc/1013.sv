module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [8:0] in0,
  input logic iv1,
  input logic [3:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [8:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [3:0] od3,
  output logic ov4,
  output logic [3:0] od4);
  logic [2:0] pv0; logic [2:0][8:0] pd0; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv0 <= 0; end else if (en0) pv0 <= pv0 << 1 | iv0; end always @(posedge clk) if (en0) pd0 <= {pd0[1:0], 9'(in0)};
  wire [8:0] nmq0 = pd0[2];
  logic [3:0] gq1; for (genvar g=0;g<4;g++) begin : cg1 logic l; wire gc; always_latch begin if (ckb == 1'b0) l <= iv1 & cfg[g];  end assign gc = ckb & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq1[g*1 +: 1] <= g; else gq1[g*1 +: 1] <= in1[g*1 +: 1] ^ gq1[g*1 +: 1]; end
  (* ram_style = "block" *) logic [3:0] sm2 [0:3]; logic [1:0] wa2, ra2; logic [3:0] rq2, r22;
  always @(posedge ckb) if (~rst_n) wa2 <= 0; else begin if (iv1) wa2 <= wa2 + 1; end
  assign ra2 = cfg[4:3] ^ wa2;
  always @(posedge ckb) begin if (iv1) sm2[wa2] = gq1; rq2 <= sm2[ra2]; end
  always @(posedge ckb) r22 <= rq2;
  logic [3:0] pv3; logic [3:0][3:0] pd3; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin pv3 <= 0; end else if (en1) pv3 <= pv3 << 1 | ^rq2; end always @(posedge ckb) if (en1) pd3 <= {pd3[2:0], 4'(rq2)};
  wire [3:0] nmq3 = pd3[3];
  logic [3:0] gq4; for (genvar g=0;g<4;g++) begin : cg4 logic l; wire gc; always_latch begin if (ckb == 1'b0) l <= iv1 & cfg[g];  end assign gc = ckb & l; always_ff @(posedge gc) gq4[g*1 +: 1] <= gq1[g*1 +: 1] ^ gq4[g*1 +: 1]; end
  assign ov0 = pv0[2]; assign od0 = nmq0;
  assign ov1 = iv1; assign od1 = gq1;
  assign ov2 = ^rq2; assign od2 = rq2;
  assign ov3 = iv1; assign od3 = gq4;
  assign ov4 = iv1; assign od4 = gq4;
endmodule
