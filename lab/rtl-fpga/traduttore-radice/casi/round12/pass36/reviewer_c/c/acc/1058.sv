module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [15:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [7:0] od3);
  logic [3:0] a0 [2]; logic signed [3:0] b0 [2]; logic [11:0] ac0 [2]; logic signed [15:0] s0;
  for (genvar g=0;g<2;g++) begin : mac0 assign a0[g] = in0[(g*4) % 13 +: 4]; assign b0[g] = cfg[g%8 +: 4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac0[g] <= 0; else begin if (iv0 & en2) ac0[g] <= cfg[15] ? '0 : ac0[g] - (a0[g] * b0[g]); end end
  always_comb begin s0 = '0; for (int j=0;j<2;j++) s0 += ac0[j]; end
  logic [3:0] lz1; logic [7:0] nn1; wire [7:0] nx1 = s0[7:0]; function automatic logic [3:0] fz1(input logic [7:0] x); fz1 = 8; for (int j=7;j>=0;j--) if (x[j]) return 7 - j; endfunction assign lz1 = fz1(nx1); assign nn1 = {nx1, nx1} >> (8 - lz1);
  logic [15:0] gq2; for (genvar g=0;g<4;g++) begin : cg2 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= iv0 & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq2[g*4 +: 4] <= g; else gq2[g*4 +: 4] <= s0[g*4 +: 4] ; end
  logic [7:0] gq3; for (genvar g=0;g<4;g++) begin : cg3 logic l; wire gc; always_latch if (!clk) l = iv0 | te; assign gc = clk & l; always_ff @(posedge gc) gq3[g*2 +: 2] <= nn1[g*2 +: 2] + 1; end
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= s0;
  assign ov1 = iv0; assign od1 = nn1;
  assign ov2 = iv0; assign od2 = gq2;
  assign ov3 = iv0; always_ff @(posedge clk) od3 <= gq3;
endmodule
