module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [8:0] in0,
  input logic iv1,
  input logic [71:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [8:0] od0,
  output logic ov1,
  output logic [8:0] od1,
  output logic ov2,
  output logic [3:0] od2);
  logic tg0; logic [2:0] sy0; logic [8:0] hd0, cq0; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg0 <= 0; else begin if (iv0) tg0 <= ~tg0; end always @(posedge ckb) if (iv0) hd0 <= in0; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy0 <= 0; else begin sy0 <= {sy0[1:0], tg0}; end always @(posedge ckb) if (^sy0[2:1]) cq0 <= hd0;
  logic [71:0] gq1; for (genvar g=0;g<4;g++) begin : cg1 logic l; wire gc; always @(*) if (~clk) l = iv1 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq1[g*18 +: 18] <= g; else gq1[g*18 +: 18] <= in1[g*18 +: 18] ^ gq1[g*18 +: 18]; end
  logic [1:0] pv2; logic [1:0][8:0] pd2; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin pv2 <= 0; end else if (en0) pv2 <= pv2 << 1 | (^sy0[2:1]); end always @(posedge ckb) if (en0) pd2 <= {pd2[0:0], 9'(cq0)};
  wire [8:0] nmq2 = pd2[1];
  logic [7:0] gq3; for (genvar g=0;g<4;g++) begin : cg3 logic l; wire gc; always_latch if (!ckb) l = (^sy0[2:1]) | te; assign gc = ckb & l; always_ff @(posedge gc) gq3[g*2 +: 2] <= cq0[g*2 +: 2] ; end
  logic [3:0] a4 [8]; logic [3:0] b4 [8]; logic [19:0] ac4 [8]; logic signed [23:0] s4;
  for (genvar g=0;g<8;g++) begin : mac4 assign a4[g] = nmq2[(g*4) % 6 +: 4]; assign b4[g] = cfg[g%8 +: 4]; always @(posedge ckb) if (~rst_n) ac4[g] <= 0; else begin if (pv2[1] & en1) ac4[g] <= cfg[15] ? '0 : ac4[g] - (a4[g] * b4[g]); end end
  assign s4 = ac4[0] + ac4[1] + ac4[2] + ac4[3] + ac4[4] + ac4[5] + ac4[6] + ac4[7];
  wire signed [7:0] x5 = gq3; logic signed [3:0] y5; wire [3:0] sh5 = cfg[7:3];
  wire signed [7:0] z5 = (x5 >>> sh5) + $signed({1'b0, sh5 != 0 && x5[sh5 - 1]}); always_comb if (z5 > 7) y5 = 7; else if (z5 < -8) y5 = {1'b1, {3{1'b0}}}; else y5 = z5[3:0];
  assign ov0 = (^sy0[2:1]); always_ff @(posedge ckb) od0 <= cq0;
  assign ov1 = pv2[1]; assign od1 = nmq2;
  assign ov2 = (^sy0[2:1]); assign od2 = y5;
endmodule
