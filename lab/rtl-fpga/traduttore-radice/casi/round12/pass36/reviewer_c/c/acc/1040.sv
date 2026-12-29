module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [15:0] in0,
  input logic iv1,
  input logic signed [3:0] in1,
  input logic iv2,
  input logic signed [23:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [4:0] od1,
  output logic ov2,
  output logic [4:0] od2,
  output logic ov3,
  output logic [4:0] od3,
  output logic ov4,
  output logic [2:0] od4,
  output logic ov5,
  output logic [4:0] od5);
  (* ram_style = "block" *) logic [15:0] sm0 [0:15]; logic [3:0] wa0, ra0; logic [15:0] rq0, r20;
  always @(posedge clk) if (~rst_n) wa0 <= 0; else begin if (iv0) wa0 <= wa0 + 1; end
  assign ra0 = cfg[6:3] ^ wa0;
  always @(posedge clk) if (iv0) sm0[wa0] <= in0; always @(posedge clk) if (en2) rq0 <= sm0[ra0];
  always @(posedge clk) r20 <= rq0;
  logic [3:0] gq1; for (genvar g=0;g<4;g++) begin : cg1 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= iv1 & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc) gq1[g*1 +: 1] <= in1[g*1 +: 1] ^ gq1[g*1 +: 1]; end
  logic [4:0] mk2; wire [4:0] rq2x = in2[4:0]; wire [4:0] hi2 = rq2x & mk2; wire [4:0] pk2 = |hi2 ? hi2 : rq2x; logic [4:0] gt2; assign gt2 = pk2 & (~pk2 + 1); always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk2 <= '1; end else if (iv2 & |gt2) mk2 <= ~(gt2 | (gt2 - 1)); end
  logic tg3; logic [2:0] sy3; logic [4:0] hd3, cq3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg3 <= 0; else begin if ((|gt2)) tg3 <= ~tg3; end always @(posedge clk) if ((|gt2)) hd3 <= gt2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy3 <= 0; else begin sy3 <= {sy3[1:0], tg3}; end always @(posedge clk) if (^sy3[2:1]) cq3 <= hd3;
  logic tg5; logic [2:0] sy5; logic [4:0] hd5, cq5; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg5 <= 0; else begin if ((|gt2)) tg5 <= ~tg5; end always @(posedge clk) if ((|gt2)) hd5 <= gt2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy5 <= 0; else begin sy5 <= {sy5[1:0], tg5}; end always @(posedge clk) if (^sy5[2:1]) cq5 <= hd5;
  logic [2:0] mk6; wire [2:0] rq6x = cq5[2:0]; wire [2:0] hi6 = rq6x & mk6; wire [2:0] pk6 = |hi6 ? hi6 : rq6x; logic [2:0] gt6; assign gt6 = pk6 & (~pk6 + 1); always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk6 <= '1; end else if ((^sy5[2:1]) & |gt6) mk6 <= ~(gt6 | (gt6 - 1)); end
  logic [4:0] m7 [5];
  logic [2:0] wp7, rp7; logic [3:0] n7; wire full7 = n7 == 5; wire ne7 = n7 != 0; wire pu7 = (^sy5[2:1]) & ~full7; wire po7 = en2 & ne7;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wp7 <= 0; end else if (pu7) wp7 <= wp7 == 4 ? '0 : wp7 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin rp7 <= 0; end else if (po7) rp7 <= rp7 == 4 ? '0 : rp7 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin n7 <= '0; end else n7 <= pu7 == po7 ? n7 : pu7 ? n7 + 1'b1 : n7 - 1'b1; end
  always @(posedge clk) if (pu7) m7[wp7] <= cq5;
  wire [4:0] nmq7 = m7[rp7];
  assign ov0 = ^rq0; always_ff @(posedge clk) od0 <= r20;
  assign ov1 = (|gt2); always_ff @(posedge clk) od1 <= gt2;
  assign ov2 = (^sy3[2:1]); always_ff @(posedge clk) od2 <= cq3;
  assign ov3 = (^sy5[2:1]); assign od3 = cq5;
  assign ov4 = (|gt6); always_ff @(posedge clk) od4 <= gt6;
  assign ov5 = ne7; assign od5 = nmq7;
endmodule
