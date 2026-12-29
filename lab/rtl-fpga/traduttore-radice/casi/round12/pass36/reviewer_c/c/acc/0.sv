module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [3:0] in0,
  input logic iv1,
  input logic signed [39:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [3:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [3:0] od3,
  output logic ov4,
  output logic [3:0] od4);
  logic [3:0] mk0; wire [3:0] rq0x = in0[3:0]; wire [3:0] hi0 = rq0x & mk0; wire [3:0] pk0 = |hi0 ? hi0 : rq0x; logic [3:0] gt0; always_comb begin gt0 = '0; for (int j=3;j>=0;j--) if (pk0[j]) gt0 = 4'(1) << j; end always_ff @(posedge ckb or negedge rst_n) if (!rst_n) mk0 <= '1; else begin if (iv0 & |gt0) mk0 <= ~(gt0 | (gt0 - 1)); end
  logic [3:0] gq1; for (genvar g=0;g<4;g++) begin : cg1 logic l; wire gc; always_latch begin if (ckb == 1'b0) l <= (|gt0) & cfg[g];  end assign gc = ckb & l; always_ff @(posedge gc) gq1[g*1 +: 1] <= gt0[g*1 +: 1] ; end
  logic tg3; logic [2:0] sy3; logic [3:0] hd3, cq3; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg3 <= 0; else begin if ((|gt0)) tg3 <= ~tg3; end always @(posedge ckb) if ((|gt0)) hd3 <= gt0; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy3 <= 0; else begin sy3 <= {sy3[1:0], tg3}; end always @(posedge ckb) if (^sy3[2:1]) cq3 <= hd3;
  (* ram_style = "block" *) logic [3:0] sm4 [31:0]; logic [4:0] wa4, ra4; logic [3:0] rq4, r24;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wa4 <= 0; else begin if ((^sy3[2:1])) wa4 <= wa4 + 1; end
  assign ra4 = cfg[7:3];
  always @(posedge ckb) begin if ((^sy3[2:1])) sm4[wa4] = cq3; rq4 <= sm4[ra4]; end
  always @(posedge ckb) r24 <= rq4;
  assign ov0 = (|gt0); always_ff @(posedge ckb) od0 <= gt0;
  assign ov1 = (|gt0); always_ff @(posedge ckb) od1 <= gq1;
  assign ov2 = (|gt0); always_ff @(posedge ckb) od2 <= gq1;
  assign ov3 = (^sy3[2:1]); always_ff @(posedge ckb) od3 <= cq3;
  assign ov4 = ^rq4; assign od4 = r24;
endmodule
