module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [23:0] in0,
  input logic iv1,
  input logic signed [39:0] in1,
  input logic iv2,
  input logic signed [31:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [2:0] od1,
  output logic ov2,
  output logic [2:0] od2);
  (* ram_style = "block" *) logic [23:0] sm0 [15:0]; logic [3:0] wa0, ra0; logic [23:0] rq0, r20;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa0 <= 0; end else if (iv0) wa0 <= wa0 + 1; end
  assign ra0 = cfg[6:3];
  always @(posedge clk) for (int b=0;b<4;b++) if (iv0 & cfg[b]) sm0[wa0][b*6 +: 6] <= in0[b*6 +: 6]; always @(posedge ckb) if (en2) rq0 <= sm0[ra0];
  always @(posedge ckb) r20 <= rq0;
  logic [2:0] mk1; wire [2:0] rq1x = rq0[2:0]; wire [2:0] hi1 = rq1x & mk1; wire [2:0] pk1 = |hi1 ? hi1 : rq1x; logic [2:0] gt1; assign gt1 = pk1 & -pk1; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) mk1 <= '1; else begin if (^rq0 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  logic tg2; logic [2:0] sy2; logic [2:0] hd2, cq2; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if ((|gt1)) tg2 <= ~tg2; end always @(posedge ckb) if ((|gt1)) hd2 <= gt1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  assign ov0 = ^rq0; always_ff @(posedge ckb) od0 <= rq0;
  assign ov1 = (^sy2[2:1]); always_ff @(posedge clk) od1 <= cq2;
  assign ov2 = (^sy2[2:1]); assign od2 = cq2;
endmodule
