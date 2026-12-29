module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [3:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [51:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [27:0] od2,
  output logic ov3,
  output logic [27:0] od3,
  output logic ov4,
  output logic [27:0] od4);
  logic [3:0] a0 [4]; logic signed [3:0] b0 [4]; logic [47:0] ac0 [4]; logic signed [51:0] s0;
  for (genvar g=0;g<4;g++) begin : mac0 assign a0[g] = in0[(g*4) % 1 +: 4]; assign b0[g] = cfg[g%8 +: 4]; always @(posedge clk) if (~rst_n) ac0[g] <= 0; else begin ac0[g] <= cfg[15] ? '0 : ac0[g] + ($signed(a0[g]) * $signed({1'b0, b0[g]})); end end
  always @* begin : acc0 integer j; s0 = ac0[0]; for (j=1;j<4;j=j+1) s0 = s0 + $signed(ac0[j]); end
  logic [2:0] lz1; logic [3:0] nn1; wire [3:0] nx1 = in0[3:0]; always_comb begin lz1 = 4; for (int j=0;j<4;j++) if (nx1[j]) lz1 = 3-j; end assign nn1 = nx1 << lz1;
  logic [3:0] pv2; logic [3:0][51:0] pd2; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv2 <= 0; end else pv2 <= pv2 << 1 | (|s0[1:0]); end always @(posedge clk) pd2 <= {pd2[2:0], 52'(s0)};
  wire [51:0] nmq2 = pd2[3];
  logic [51:0] m3 [5];
  logic [2:0] wp3, rp3; logic [3:0] n3; wire full3 = n3 == 5; wire ne3 = n3 != 0; wire pu3 = (|s0[1:0]) & ~full3; wire po3 = en1 & ne3;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp3 <= 0; else begin if (pu3) wp3 <= wp3 == 4 ? '0 : wp3 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp3 <= 0; else begin if (po3) rp3 <= rp3 == 4 ? '0 : rp3 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n3 <= '0; else begin n3 <= pu3 == po3 ? n3 : pu3 ? n3 + 1'b1 : n3 - 1'b1; end
  always @(posedge clk) if (pu3) m3[wp3] <= s0;
  wire [51:0] nmq3 = m3[rp3];
  (* ram_style = "block" *) logic [51:0] sm4 [16]; logic [3:0] wa4, ra4; logic [51:0] rq4, r24;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa4 <= 0; end else if (ne3) wa4 <= wa4 + 1; end
  assign ra4 = cfg[6:3] ^ wa4;
  always @(posedge clk) begin if (ne3) sm4[wa4] <= nmq3; if (en1) rq4 <= sm4[ra4]; end
  always @(posedge clk) r24 <= rq4;
  logic [4:0] lz5; logic [27:0] nn5; wire [27:0] nx5 = nmq2[27:0]; always_comb begin lz5 = 28; for (int j=0;j<28;j++) if (nx5[j]) lz5 = 27-j; end assign nn5 = nx5 << lz5 >> cfg[1:0];
  logic [2:0] pv6; logic [27:0] pd6 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv6 <= 0; else begin if (en0) pv6 <= {pv6[1:0], pv2[3]}; end always @(posedge clk) if (en0) begin pd6[0] <= nn5; for (int j=1;j<3;j++) pd6[j] <= pd6[j-1]; end
  wire [27:0] nmq6 = pd6[2];
  assign ov0 = (|s0[1:0]); always_ff @(posedge clk) od0 <= s0;
  assign ov1 = iv0; assign od1 = nn1;
  assign ov2 = pv2[3]; always_ff @(posedge clk) od2 <= nn5;
  assign ov3 = pv6[2]; always_ff @(posedge clk) od3 <= nmq6;
  assign ov4 = pv6[2]; assign od4 = nmq6;
endmodule
