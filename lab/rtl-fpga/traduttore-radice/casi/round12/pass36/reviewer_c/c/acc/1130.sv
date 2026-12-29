module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [127:0] in0,
  input logic iv1,
  input logic signed [23:0] in1,
  input logic iv2,
  input logic signed [31:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [51:0] od1,
  output logic ov2,
  output logic [27:0] od2,
  output logic ov3,
  output logic [27:0] od3,
  output logic ov4,
  output logic [27:0] od4,
  output logic ov5,
  output logic [27:0] od5,
  output logic ov6,
  output logic [27:0] od6,
  output logic ov7,
  output logic [27:0] od7);
  logic [23:0] m0 [3];
  logic [1:0] wp0, rp0; logic [2:0] n0; wire full0 = n0 == 3; wire ne0 = n0 != 0; wire pu0 = iv1 & ~full0; wire po0 = en0 & ne0;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wp0 <= 0; else begin if (pu0) wp0 <= wp0 == 2 ? '0 : wp0 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) rp0 <= 0; else begin if (po0) rp0 <= rp0 == 2 ? '0 : rp0 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) n0 <= '0; else begin n0 <= n0 + pu0 - po0; end
  always @(posedge ckb) if (pu0) m0[wp0] <= in1;
  wire [23:0] nmq0 = m0[rp0];
  logic [7:0] a1 [3]; logic signed [7:0] b1 [3]; logic [47:0] ac1 [3]; logic signed [51:0] s1;
  for (genvar g=0;g<3;g++) begin : mac1 assign a1[g] = in1[(g*8) % 17 +: 8]; assign b1[g] = cfg[g%8 +: 8]; always @(posedge ckb) if (~rst_n) ac1[g] <= '0; else begin ac1[g] <= cfg[15] ? '0 : ac1[g] + (cfg[4] ? a1[g] * b1[g] : a1[g] - b1[g]); end end
  always_comb begin s1 = '0; for (int j=0;j<3;j++) s1 += ac1[j]; end
  logic signed [7:0] a2 [4]; logic signed [7:0] b2 [4]; logic signed [23:0] ac2 [4]; logic signed [27:0] s2;
  for (genvar g=0;g<4;g++) begin : mac2 assign a2[g] = nmq0[(g*8) % 17 +: 8]; assign b2[g] = cfg[g%8 +: 8]; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin ac2[g] <= 0; end else ac2[g] <= cfg[15] ? '0 : ac2[g] + (a2[g] * b2[g]); end end
  always_comb begin s2 = '0; for (int j=0;j<4;j++) s2 += ac2[j]; end
  logic [23:0] gq3; for (genvar g=0;g<2;g++) begin : cg3 logic l; wire gc; always_latch begin if (ckb == 1'b0) l <= ne0 & cfg[g];  end assign gc = ckb & l; always_ff @(posedge gc) gq3[g*12 +: 12] <= nmq0[g*12 +: 12] ; end
  logic [4:0] a4 [3]; logic [4:0] b4 [3]; logic [23:0] ac4 [3]; logic signed [27:0] s4;
  for (genvar g=0;g<3;g++) begin : mac4 assign a4[g] = s1[(g*5) % 48 +: 5]; assign b4[g] = cfg[g%8 +: 5]; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin ac4[g] <= 0; end else ac4[g] <= cfg[15] ? '0 : ac4[g] - (cfg[4] ? a4[g] * b4[g] : a4[g] - b4[g]); end end
  always_comb begin s4 = '0; for (int j=0;j<3;j++) s4 += ac4[j]; end
  logic tg5; logic [2:0] sy5; logic [27:0] hd5, cq5; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg5 <= 0; else begin if ((|s4[1:0])) tg5 <= ~tg5; end always @(posedge ckb) if ((|s4[1:0])) hd5 <= s4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy5 <= 0; else begin sy5 <= {sy5[1:0], tg5}; end always @(posedge clk) if (^sy5[2:1]) cq5 <= hd5;
  logic [1:0] pv6; logic [1:0][27:0] pd6; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv6 <= 0; end else if (en2) pv6 <= pv6 << 1 | (^sy5[2:1]); end always @(posedge clk) if (en2) pd6 <= {pd6[0:0], 28'(cq5)};
  wire [27:0] nmq6 = pd6[1];
  logic tg7; logic [2:0] sy7; logic [27:0] hd7, cq7; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg7 <= 0; else begin if ((^sy5[2:1])) tg7 <= ~tg7; end always @(posedge clk) if ((^sy5[2:1])) hd7 <= cq5; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy7 <= 0; else begin sy7 <= {sy7[1:0], tg7}; end always @(posedge clk) if (^sy7[2:1]) cq7 <= hd7;
  assign ov0 = ne0; always_ff @(posedge ckb) od0 <= nmq0;
  assign ov1 = iv1; assign od1 = s1;
  assign ov2 = ne0; assign od2 = s2;
  assign ov3 = (|s4[1:0]); assign od3 = s4;
  assign ov4 = (^sy5[2:1]); assign od4 = cq5;
  assign ov5 = pv6[1]; always_ff @(posedge clk) od5 <= nmq6;
  assign ov6 = (^sy7[2:1]); always_ff @(posedge clk) od6 <= cq7;
  assign ov7 = (^sy7[2:1]); assign od7 = cq7;
endmodule
