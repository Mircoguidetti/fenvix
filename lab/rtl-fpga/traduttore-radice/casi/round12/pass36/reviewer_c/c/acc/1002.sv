module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [15:0] in0,
  input logic iv1,
  input logic [23:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [51:0] od3);
  logic [4:0] lz0; logic [15:0] nn0; wire [15:0] nx0 = in0[15:0]; always_comb begin lz0 = 16; for (int j=0;j<16;j++) if (nx0[j]) lz0 = 15-j; end assign nn0 = nx0 << lz0;
  logic [3:0] lz1; logic [7:0] nn1; wire [7:0] nx1 = in0[7:0]; function automatic logic [3:0] fz1(input logic [7:0] x); fz1 = 8; for (int j=7;j>=0;j--) if (x[j]) return 7 - j; endfunction assign lz1 = fz1(nx1); assign nn1 = {nx1, nx1} >> (8 - lz1);
  logic [3:0][7:0] m2;
  logic [1:0] wp2, rp2; logic [2:0] n2; wire full2 = n2 == 4; wire ne2 = n2 != 0; wire pu2 = iv0 & ~full2; wire po2 = en2 & ne2;
  always @(posedge clk) if (~rst_n) wp2 <= 0; else begin if (pu2) wp2 <= wp2 + 1; end
  always @(posedge clk) if (~rst_n) rp2 <= 0; else begin if (po2) rp2 <= rp2 + 1; end
  always @(posedge clk) if (~rst_n) n2 <= '0; else begin n2 <= pu2 == po2 ? n2 : pu2 ? n2 + 1'b1 : n2 - 1'b1; end
  always @(posedge clk) if (pu2) m2[wp2] <= nn1;
  wire [7:0] nmq2 = m2[rp2];
  wire signed [7:0] x3 = nmq2; logic signed [3:0] y3; wire [3:0] sh3 = cfg[7:3];
  wire signed [7:0] z3 = (x3 >>> sh3) + $signed({1'b0, sh3 != 0 && x3[sh3 - 1]}); always_comb if (z3 > 7) y3 = 7; else if (z3 < -8) y3 = {1'b1, {3{1'b0}}}; else y3 = z3[3:0];
  logic tg4; logic [2:0] sy4; logic [7:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (ne2) tg4 <= ~tg4; end always @(posedge clk) if (ne2) hd4 <= nmq2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  typedef enum logic [1:0] {I5, L5, X5, D5} st5_t; st5_t cs5, ns5; logic [7:0] ct5; logic go5; always_comb begin ns5 = cs5; go5 = 1'b0; priority case (cs5) I5: if (ne2) ns5 = L5; L5: ns5 = en0 ? X5 : L5; X5: begin go5 = 1; if (ct5 == cfg[7:0]) ns5 = D5; end D5: ns5 = I5; default: ns5 = I5; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs5 <= I5; else begin cs5 <= ns5; end always @(posedge clk) if (cs5 == I5) ct5 <= 0; else if (go5) ct5 <= ct5 + 1; logic [7:0] fd5; always @(posedge clk) if (cs5 inside {I5, L5}) fd5 <= nmq2; else if (go5) fd5 <= {fd5[0], fd5} >> 1;
  logic [2:0] lz6; logic [3:0] nn6; wire [3:0] nx6 = y3[3:0]; always_comb begin lz6 = '0; for (int j=3;j>=0;j--) begin if (nx6[j]) break; lz6 = lz6 + 1; end end assign nn6 = nx6 << lz6;
  logic signed [3:0] a7 [3]; logic signed [3:0] b7 [3]; logic signed [47:0] ac7 [3]; logic signed [51:0] s7;
  for (genvar g=0;g<3;g++) begin : mac7 assign a7[g] = cq4[(g*4) % 5 +: 4]; assign b7[g] = cfg[g%8 +: 4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac7[g] <= 0; else begin ac7[g] <= cfg[15] ? '0 : ac7[g] + ($signed(a7[g]) * $signed({1'b0, b7[g]})); end end
  assign s7 = ac7[0] + ac7[1] + ac7[2];
  assign ov0 = iv0; assign od0 = nn0;
  assign ov1 = (^sy4[2:1]); assign od1 = cq4;
  assign ov2 = ne2; always_ff @(posedge clk) od2 <= nn6;
  assign ov3 = (|s7[1:0]); assign od3 = s7;
endmodule
