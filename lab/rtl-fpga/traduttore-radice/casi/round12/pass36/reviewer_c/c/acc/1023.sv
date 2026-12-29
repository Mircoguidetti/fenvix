module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [63:0] in0,
  input logic iv1,
  input logic signed [23:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [23:0] od1,
  output logic ov2,
  output logic [23:0] od2,
  output logic ov3,
  output logic [23:0] od3,
  output logic ov4,
  output logic [23:0] od4);
  logic tg0; logic [2:0] sy0; logic [23:0] hd0, cq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg0 <= 0; else begin if (iv1) tg0 <= ~tg0; end always @(posedge clk) if (iv1) hd0 <= in1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy0 <= 0; else begin sy0 <= {sy0[1:0], tg0}; end always @(posedge clk) if (^sy0[2:1]) cq0 <= hd0;
  logic [4:0] mk1; wire [4:0] rq1x = in0[4:0]; wire [4:0] hi1 = rq1x & mk1; wire [4:0] pk1 = |hi1 ? hi1 : rq1x; logic [4:0] gt1; always_comb begin gt1 = '0; for (int j=4;j>=0;j--) if (pk1[j]) gt1 = 5'(1) << j; end always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk1 <= '1; else begin if (iv0 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  (* ram_style = "block" *) logic [23:0] sm2 [8]; logic [2:0] wa2, ra2; logic [23:0] rq2, r22;
  always @(posedge clk) if (~rst_n) wa2 <= 0; else begin if (iv1) wa2 <= wa2 + 1; end
  assign ra2 = cfg[5:3] ^ wa2;
  always @(posedge clk) if (iv1) sm2[wa2] <= in1; always @(posedge clk) if (en2) rq2 <= sm2[ra2];
  always @(posedge clk) r22 <= rq2;
  logic [23:0] gq3; for (genvar g=0;g<4;g++) begin : cg3 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= iv1 & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq3[g*6 +: 6] <= g; else gq3[g*6 +: 6] <= rq2[g*6 +: 6] ^ gq3[g*6 +: 6]; end
  (* ram_style = "block" *) logic [23:0] sm4 [0:15]; logic [3:0] wa4, ra4; logic [23:0] rq4, r24;
  always @(posedge clk) if (~rst_n) wa4 <= 0; else begin if (iv1) wa4 <= wa4 + 1; end
  assign ra4 = cfg[6:3] ^ wa4;
  always @(posedge clk) if (iv1) sm4[wa4] <= rq2; always @(posedge clk) if (en1) rq4 <= sm4[ra4];
  always @(posedge clk) r24 <= rq4;
  assign ov0 = (^sy0[2:1]); always_ff @(posedge clk) od0 <= cq0;
  assign ov1 = iv1; assign od1 = rq2;
  assign ov2 = iv1; always_ff @(posedge clk) od2 <= gq3;
  assign ov3 = iv1; always_ff @(posedge clk) od3 <= r24;
  assign ov4 = iv1; always_ff @(posedge clk) od4 <= r24;
endmodule
