module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [23:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [27:0] od0,
  output logic ov1,
  output logic [19:0] od1,
  output logic ov2,
  output logic [23:0] od2);
  logic signed [7:0] a0 [2]; logic signed [7:0] b0 [2]; logic signed [23:0] ac0 [2]; logic signed [27:0] s0;
  for (genvar g=0;g<2;g++) begin : mac0 assign a0[g] = in0[(g*8) % 17 +: 8]; assign b0[g] = cfg[g%8 +: 8]; always @(posedge clk) begin if (iv0) ac0[g] <= cfg[15] ? '0 : ac0[g] + (cfg[4] ? a0[g] * b0[g] : a0[g] - b0[g]); if (!rst_n) ac0[g] <= '1; end end
  always @* begin : acc0 integer j; s0 = ac0[0]; for (j=1;j<2;j=j+1) s0 = s0 + $signed(ac0[j]); end
  logic [23:0] gq1; for (genvar g=0;g<4;g++) begin : cg1 logic l; wire gc; always_latch if (!clk) l = iv0 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq1[g*6 +: 6] <= g; else gq1[g*6 +: 6] <= in0[g*6 +: 6] + 1; end
  logic signed [4:0] a2 [4]; logic [4:0] b2 [4]; logic signed [15:0] ac2 [4]; logic signed [19:0] s2;
  for (genvar g=0;g<4;g++) begin : mac2 assign a2[g] = in0[(g*5) % 20 +: 5]; assign b2[g] = cfg[g%8 +: 5]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac2[g] <= 0; else begin if (iv0) ac2[g] <= cfg[15] ? '0 : ac2[g] + (16'(a2[g]) * b2[g]); end end
  always @* begin : acc2 integer j; s2 = ac2[0]; for (j=1;j<4;j=j+1) s2 = s2 + $signed(ac2[j]); end
  logic [23:0] m3 [3];
  logic [1:0] wp3, rp3; logic [2:0] n3; wire full3 = n3 == 3; wire ne3 = n3 != 0; wire pu3 = iv0 & ~full3; wire po3 = en2 & ne3;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp3 <= 0; else begin if (pu3) wp3 <= wp3 == 2 ? '0 : wp3 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp3 <= 0; else begin if (po3) rp3 <= rp3 == 2 ? '0 : rp3 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n3 <= '0; else begin n3 <= pu3 == po3 ? n3 : pu3 ? n3 + 1'b1 : n3 - 1'b1; end
  always @(posedge clk) if (pu3) m3[wp3] <= gq1;
  wire [23:0] nmq3 = m3[rp3];
  logic tg4; logic [2:0] sy4; logic [23:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (iv0) tg4 <= ~tg4; end always @(posedge clk) if (iv0) hd4 <= gq1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  assign ov0 = (|s0[1:0]); always_ff @(posedge clk) od0 <= s0;
  assign ov1 = (|s2[1:0]); always_ff @(posedge clk) od1 <= s2;
  assign ov2 = (^sy4[2:1]); assign od2 = cq4;
endmodule
