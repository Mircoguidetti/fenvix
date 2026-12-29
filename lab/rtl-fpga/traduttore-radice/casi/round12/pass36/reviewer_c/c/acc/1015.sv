module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [63:0] in0,
  input logic iv1,
  input logic signed [39:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [63:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [2:0] od3,
  output logic ov4,
  output logic [63:0] od4,
  output logic ov5,
  output logic [2:0] od5,
  output logic ov6,
  output logic [19:0] od6,
  output logic ov7,
  output logic [19:0] od7,
  output logic ov8,
  output logic [19:0] od8);
  typedef struct packed { logic [7:0] x; logic [54:0] y; logic [0:0] z; } t0; t0 [1:0] p0; t0 o0; always_ff @(posedge clk) begin if (iv0) p0 <= {p0[0], t0'(in0)}; o0.x <= p0[1].x + p0[0].y; o0.y <= p0[cfg[0]].y ^ p0[0].x; o0.z <= p0[0].x > p0[1].z ? p0[1].z : -p0[0].y; end
  (* ram_style = "block" *) logic [63:0] sm1 [8]; logic [2:0] wa1, ra1; logic [63:0] rq1, r21;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa1 <= 0; end else if (iv0) wa1 <= wa1 + 1; end
  assign ra1 = cfg[5:3];
  always @(posedge clk) for (int b=0;b<4;b++) if (iv0 & cfg[b]) sm1[wa1][b*16 +: 16] <= o0[b*16 +: 16]; always @(posedge clk) if (en1) rq1 <= sm1[ra1];
  always @(posedge clk) r21 <= rq1;
  logic [4:0] lz2; logic [15:0] nn2; wire [15:0] nx2 = in1[15:0]; always_comb begin lz2 = 16; for (int j=0;j<16;j++) if (nx2[j]) lz2 = 15-j; end assign nn2 = nx2 << lz2;
  logic [2:0] mk3; wire [2:0] rq3x = nn2[2:0]; wire [2:0] hi3 = rq3x & mk3; wire [2:0] pk3 = |hi3 ? hi3 : rq3x; logic [2:0] gt3; always_comb begin gt3 = '0; for (int j=2;j>=0;j--) if (pk3[j]) gt3 = 3'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk3 <= '1; end else if (iv1 & |gt3) mk3 <= ~(gt3 | (gt3 - 1)); end
  (* ram_style = "block" *) logic [63:0] sm4 [0:7]; logic [2:0] wa4, ra4; logic [63:0] rq4, r24;
  always @(posedge clk) if (~rst_n) wa4 <= 0; else begin if (^rq1) wa4 <= wa4 + 1; end
  assign ra4 = cfg[5:3] ^ wa4;
  always @(posedge clk) begin if (^rq1) sm4[wa4] = r21; rq4 <= sm4[ra4]; end
  always @(posedge clk) r24 <= rq4;
  logic [2:0] mk5; wire [2:0] rq5x = gt3[2:0]; wire [2:0] hi5 = rq5x & mk5; wire [2:0] pk5 = |hi5 ? hi5 : rq5x; logic [2:0] gt5; assign gt5 = pk5 & (~pk5 + 1); always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk5 <= '1; end else if ((|gt3) & |gt5) mk5 <= ~(gt5 | (gt5 - 1)); end
  logic [7:0] a6 [4]; logic [7:0] b6 [4]; logic [15:0] ac6 [4]; logic signed [19:0] s6;
  for (genvar g=0;g<4;g++) begin : mac6 assign a6[g] = gt3[(g*8) % 1 +: 3]; assign b6[g] = cfg[g%8 +: 8]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac6[g] <= '1; else begin ac6[g] <= cfg[15] ? '0 : ac6[g] + ($signed(a6[g]) * $signed({1'b0, b6[g]})); end end
  assign s6 = ac6[0] + ac6[1] + ac6[2] + ac6[3];
  (* ram_style = "block" *) logic [19:0] sm7 [0:7]; logic [2:0] wa7, ra7; logic [19:0] rq7, r27;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa7 <= 0; end else if ((|gt3)) wa7 <= wa7 + 1; end
  assign ra7 = cfg[5:3] ^ wa7;
  always @(posedge clk) begin if ((|gt3)) sm7[wa7] <= s6; if (en1) rq7 <= sm7[ra7]; end
  always @(posedge clk) r27 <= rq7;
  assign ov0 = iv0; assign od0 = o0;
  assign ov1 = ^rq1; assign od1 = r21;
  assign ov2 = iv1; always_ff @(posedge clk) od2 <= nn2;
  assign ov3 = (|gt3); assign od3 = gt3;
  assign ov4 = ^rq1; always_ff @(posedge clk) od4 <= r24;
  assign ov5 = (|gt5); always_ff @(posedge clk) od5 <= gt5;
  assign ov6 = (|gt3); always_ff @(posedge clk) od6 <= s6;
  assign ov7 = (|gt3); assign od7 = rq7;
  assign ov8 = (|gt3); always_ff @(posedge clk) od8 <= rq7;
endmodule
