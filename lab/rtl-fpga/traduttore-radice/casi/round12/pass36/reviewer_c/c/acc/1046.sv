module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [7:0] in0,
  input logic iv1,
  input logic [15:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [7:0] od2,
  output logic ov3,
  output logic [4:0] od3,
  output logic ov4,
  output logic [7:0] od4,
  output logic ov5,
  output logic [7:0] od5);
  logic [3:0] lz1; logic [7:0] nn1; wire [7:0] nx1 = in0[7:0]; always_comb begin lz1 = '0; for (int j=7;j>=0;j--) begin if (nx1[j]) break; lz1 = lz1 + 1; end end assign nn1 = {nx1, nx1} >> (8 - lz1);
  (* ram_style = "block" *) logic [7:0] sm2 [8]; logic [2:0] wa2, ra2; logic [7:0] rq2, r22;
  always @(posedge clk) if (~rst_n) wa2 <= 0; else begin if (iv0) wa2 <= wa2 + 1; end
  assign ra2 = cfg[5:3];
  always @(posedge clk) begin if (iv0) sm2[wa2] = in0; rq2 <= sm2[ra2]; end
  always @(posedge clk) r22 <= rq2;
  logic [7:0] gq4; for (genvar g=0;g<2;g++) begin : cg4 logic l; wire gc; always @(*) if (~clk) l = ^rq2 | te; assign gc = clk & l; always_ff @(posedge gc) gq4[g*4 +: 4] <= r22[g*4 +: 4] + 1; end
  logic tg5; logic [2:0] sy5; logic [7:0] hd5, cq5; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg5 <= 0; else begin if (^rq2) tg5 <= ~tg5; end always @(posedge clk) if (^rq2) hd5 <= r22; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy5 <= 0; else begin sy5 <= {sy5[1:0], tg5}; end always @(posedge clk) if (^sy5[2:1]) cq5 <= hd5;
  logic [4:0] mk6; wire [4:0] rq6x = r22[4:0]; wire [4:0] hi6 = rq6x & mk6; wire [4:0] pk6 = |hi6 ? hi6 : rq6x; logic [4:0] gt6; always_comb begin gt6 = '0; for (int j=4;j>=0;j--) if (pk6[j]) gt6 = 5'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk6 <= '1; end else if (^rq2 & |gt6) mk6 <= ~(gt6 | (gt6 - 1)); end
  logic [7:0] m7 [3];
  logic [1:0] wp7, rp7; logic [2:0] n7; wire full7 = n7 == 3; wire ne7 = n7 != 0; wire pu7 = (^sy5[2:1]) & ~full7; wire po7 = en0 & ne7;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wp7 <= 0; end else if (pu7) wp7 <= wp7 == 2 ? '0 : wp7 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin rp7 <= 0; end else if (po7) rp7 <= rp7 == 2 ? '0 : rp7 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin n7 <= '0; end else n7 <= pu7 == po7 ? n7 : pu7 ? n7 + 1'b1 : n7 - 1'b1; end
  always @(posedge clk) if (pu7) m7[wp7] <= cq5;
  wire [7:0] nmq7 = m7[rp7];
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= in0;
  assign ov1 = iv0; always_ff @(posedge clk) od1 <= nn1;
  assign ov2 = (^sy5[2:1]); always_ff @(posedge clk) od2 <= cq5;
  assign ov3 = (|gt6); always_ff @(posedge clk) od3 <= gt6;
  assign ov4 = ne7; assign od4 = nmq7;
  assign ov5 = ne7; assign od5 = nmq7;
endmodule
