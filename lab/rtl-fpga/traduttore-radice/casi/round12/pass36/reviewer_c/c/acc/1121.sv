module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [127:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [127:0] od0,
  output logic ov1,
  output logic [51:0] od1,
  output logic ov2,
  output logic [4:0] od2,
  output logic ov3,
  output logic [4:0] od3,
  output logic ov4,
  output logic [4:0] od4,
  output logic ov5,
  output logic [4:0] od5);
  logic tg0; logic [2:0] sy0; logic [127:0] hd0, cq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg0 <= 0; else begin if (iv0) tg0 <= ~tg0; end always @(posedge clk) if (iv0) hd0 <= in0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy0 <= 0; else begin sy0 <= {sy0[1:0], tg0}; end always @(posedge clk) if (^sy0[2:1]) cq0 <= hd0;
  logic signed [3:0] a1 [2]; logic [3:0] b1 [2]; logic signed [47:0] ac1 [2]; logic signed [51:0] s1;
  for (genvar g=0;g<2;g++) begin : mac1 assign a1[g] = in0[(g*4) % 125 +: 4]; assign b1[g] = cfg[g%8 +: 4]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac1[g] <= '1; end else if (iv0) ac1[g] <= cfg[15] ? '0 : ac1[g] + (a1[g] * b1[g]); end end
  assign s1 = ac1[0] + ac1[1];
  logic [4:0] mk2; wire [4:0] rq2x = cq0[4:0]; wire [4:0] hi2 = rq2x & mk2; wire [4:0] pk2 = |hi2 ? hi2 : rq2x; logic [4:0] gt2; assign gt2 = pk2 & (~pk2 + 1); always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk2 <= '1; else begin if ((^sy0[2:1]) & |gt2) mk2 <= ~(gt2 | (gt2 - 1)); end
  logic [7:0][4:0] m4;
  logic [2:0] wp4, rp4; logic [3:0] n4; wire full4 = n4 == 8; wire ne4 = n4 != 0; wire pu4 = (|gt2) & ~full4; wire po4 = en0 & ne4;
  always @(posedge clk) if (~rst_n) wp4 <= 0; else begin if (pu4) wp4 <= wp4 + 1; end
  always @(posedge clk) if (~rst_n) rp4 <= 0; else begin if (po4) rp4 <= rp4 + 1; end
  always @(posedge clk) if (~rst_n) n4 <= '0; else begin n4 <= n4 + pu4 - po4; end
  always @(posedge clk) if (pu4) m4[wp4] <= gt2;
  wire [4:0] nmq4 = m4[rp4];
  logic [4:0] gq7; for (genvar g=0;g<1;g++) begin : cg7 logic l; wire gc; always_latch if (!clk) l = (|gt2) | te; assign gc = clk & l; always_ff @(posedge gc) gq7[g*5 +: 5] <= gt2[g*5 +: 5] ^ gq7[g*5 +: 5]; end
  assign ov0 = (^sy0[2:1]); assign od0 = cq0;
  assign ov1 = (|s1[1:0]); assign od1 = s1;
  assign ov2 = (|gt2); always_ff @(posedge clk) od2 <= gt2;
  assign ov3 = (|gt2); always_ff @(posedge clk) od3 <= gt2;
  assign ov4 = (|gt2); always_ff @(posedge clk) od4 <= gt2;
  assign ov5 = (|gt2); assign od5 = gq7;
endmodule
