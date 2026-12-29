module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [39:0] in0,
  input logic iv1,
  input logic signed [63:0] in1,
  input logic iv2,
  input logic [127:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [127:0] od0,
  output logic ov1,
  output logic [127:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3,
  output logic ov4,
  output logic [4:0] od4,
  output logic ov5,
  output logic [15:0] od5,
  output logic ov6,
  output logic [15:0] od6,
  output logic ov7,
  output logic [15:0] od7);
  (* ram_style = "block" *) logic [127:0] sm0 [31:0]; logic [4:0] wa0, ra0; logic [127:0] rq0, r20;
  always @(posedge clk) if (~rst_n) wa0 <= 0; else begin if (iv2) wa0 <= wa0 + 1; end
  assign ra0 = cfg[7:3];
  always @(posedge clk) if (iv2) begin if (cfg[0]) sm0[wa0][31:0] <= in2[31:0]; if (cfg[1]) sm0[wa0][63:32] <= in2[63:32]; if (cfg[2]) sm0[wa0][95:64] <= in2[95:64]; if (cfg[3]) sm0[wa0][127:96] <= in2[127:96]; end always @(posedge clk) if (en2) rq0 <= sm0[ra0];
  always @(posedge clk) r20 <= rq0;
  logic [3:0][63:0] m1;
  logic [1:0] wp1, rp1; logic [2:0] n1; wire full1 = n1 == 4; wire ne1 = n1 != 0; wire pu1 = iv1 & ~full1; wire po1 = en0 & ne1;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wp1 <= 0; end else if (pu1) wp1 <= wp1 == 3 ? '0 : wp1 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin rp1 <= 0; end else if (po1) rp1 <= rp1 + 1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin n1 <= '0; end else n1 <= pu1 == po1 ? n1 : pu1 ? n1 + 1'b1 : n1 - 1'b1; end
  always @(posedge clk) if (pu1) m1[wp1] <= in1;
  wire [63:0] nmq1 = m1[rp1];
  logic tg2; logic [2:0] sy2; logic [127:0] hd2, cq2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if (iv2) tg2 <= ~tg2; end always @(posedge clk) if (iv2) hd2 <= in2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  logic signed [3:0] a3 [8]; logic signed [3:0] b3 [8]; logic signed [11:0] ac3 [8]; logic signed [15:0] s3;
  for (genvar g=0;g<8;g++) begin : mac3 assign a3[g] = cq2[(g*4) % 125 +: 4]; assign b3[g] = cfg[g%8 +: 4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac3[g] <= '1; else begin ac3[g] <= cfg[15] ? '0 : ac3[g] - (cfg[4] ? a3[g] * b3[g] : a3[g] - b3[g]); end end
  always_comb begin s3 = '0; for (int j=0;j<8;j++) s3 += ac3[j]; end
  (* ram_style = "block" *) logic [15:0] sm4 [16]; logic [3:0] wa4, ra4; logic [15:0] rq4, r24;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa4 <= 0; end else if ((^sy2[2:1])) wa4 <= wa4 + 1; end
  assign ra4 = cfg[6:3] ^ wa4;
  always @(posedge clk) if ((^sy2[2:1])) sm4[wa4] <= s3; always @(posedge clk) if (en1) rq4 <= sm4[ra4];
  always @(posedge clk) r24 <= rq4;
  logic [4:0] mk5; wire [4:0] rq5x = s3[4:0]; wire [4:0] hi5 = rq5x & mk5; wire [4:0] pk5 = |hi5 ? hi5 : rq5x; logic [4:0] gt5; always_comb begin gt5 = '0; for (int j=4;j>=0;j--) if (pk5[j]) gt5 = 5'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk5 <= '1; end else if ((^sy2[2:1]) & |gt5) mk5 <= ~(gt5 | (gt5 - 1)); end
  logic [2:0] pv6; logic [2:0][15:0] pd6; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv6 <= 0; end else pv6 <= pv6 << 1 | (^sy2[2:1]); end always @(posedge clk) pd6 <= {pd6[1:0], 16'(s3)};
  wire [15:0] nmq6 = pd6[2];
  logic [15:0] gq7; for (genvar g=0;g<1;g++) begin : cg7 logic l; wire gc; always_latch if (!clk) l = (^sy2[2:1]) | te; assign gc = clk & l; always_ff @(posedge gc) gq7[g*16 +: 16] <= r24[g*16 +: 16] + 1; end
  assign ov0 = iv2; assign od0 = r20;
  assign ov1 = (^sy2[2:1]); always_ff @(posedge clk) od1 <= cq2;
  assign ov2 = (^sy2[2:1]); assign od2 = s3;
  assign ov3 = (^sy2[2:1]); assign od3 = r24;
  assign ov4 = (|gt5); assign od4 = gt5;
  assign ov5 = pv6[2]; always_ff @(posedge clk) od5 <= nmq6;
  assign ov6 = (^sy2[2:1]); assign od6 = gq7;
  assign ov7 = (^sy2[2:1]); always_ff @(posedge clk) od7 <= gq7;
endmodule
