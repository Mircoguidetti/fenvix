module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [71:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [71:0] od0,
  output logic ov1,
  output logic [27:0] od1,
  output logic ov2,
  output logic [27:0] od2,
  output logic ov3,
  output logic [15:0] od3,
  output logic ov4,
  output logic [15:0] od4);
  logic [71:0] m0 [3];
  logic [1:0] wp0, rp0; logic [2:0] n0; wire full0 = n0 == 3; wire ne0 = n0 != 0; wire pu0 = iv0 & ~full0; wire po0 = en2 & ne0;
  always @(posedge clk) if (~rst_n) wp0 <= 0; else begin if (pu0) wp0 <= wp0 == 2 ? '0 : wp0 + 1'b1; end
  always @(posedge clk) if (~rst_n) rp0 <= 0; else begin if (po0) rp0 <= rp0 == 2 ? '0 : rp0 + 1'b1; end
  always @(posedge clk) if (~rst_n) n0 <= '0; else begin n0 <= pu0 == po0 ? n0 : pu0 ? n0 + 1'b1 : n0 - 1'b1; end
  always @(posedge clk) if (pu0) m0[wp0] <= in0;
  wire [71:0] nmq0 = m0[rp0];
  logic [4:0] lz1; logic [27:0] nn1; wire [27:0] nx1 = in0[27:0]; function automatic logic [4:0] fz1(input logic [27:0] x); fz1 = 28; for (int j=27;j>=0;j--) if (x[j]) return 27 - j; endfunction assign lz1 = fz1(nx1); assign nn1 = {nx1, nx1} >> (28 - lz1);
  logic signed [7:0] a2 [4]; logic signed [7:0] b2 [4]; logic signed [47:0] ac2 [4]; logic signed [51:0] s2;
  for (genvar g=0;g<4;g++) begin : mac2 assign a2[g] = in0[(g*8) % 65 +: 8]; assign b2[g] = cfg[g%8 +: 8]; always @(posedge clk) if (~rst_n) ac2[g] <= 0; else begin ac2[g] <= cfg[15] ? '0 : ac2[g] - ($signed(a2[g]) * $signed({1'b0, b2[g]})); end end
  always @* begin : acc2 integer j; s2 = ac2[0]; for (j=1;j<4;j=j+1) s2 = s2 + $signed(ac2[j]); end
  logic signed [7:0] a3 [2]; logic [7:0] b3 [2]; logic signed [11:0] ac3 [2]; logic signed [15:0] s3;
  for (genvar g=0;g<2;g++) begin : mac3 assign a3[g] = s2[(g*8) % 45 +: 8]; assign b3[g] = cfg[g%8 +: 8]; always @(posedge clk) if (~rst_n) ac3[g] <= '0; else begin ac3[g] <= cfg[15] ? '0 : ac3[g] - ($signed(a3[g]) * $signed({1'b0, b3[g]})); end end
  assign s3 = ac3[0] + ac3[1];
  logic tg4; logic [2:0] sy4; logic [27:0] hd4, cq4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (iv0) tg4 <= ~tg4; end always @(posedge clk) if (iv0) hd4 <= nn1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge clk) if (^sy4[2:1]) cq4 <= hd4;
  wire signed [27:0] x5 = cq4; logic signed [15:0] y5; wire [3:0] sh5 = cfg[7:3];
  wire signed [27:0] z5 = (x5 + (sh5 == 0 ? 0 : (28'sd1 <<< (sh5 - 1)))) >>> sh5; always_comb if (z5 > 32767) y5 = 32767; else if (z5 < -32768) y5 = {1'b1, {15{1'b0}}}; else y5 = z5[15:0];
  assign ov0 = ne0; assign od0 = nmq0;
  assign ov1 = iv0; assign od1 = nn1;
  assign ov2 = (^sy4[2:1]); always_ff @(posedge clk) od2 <= cq4;
  assign ov3 = (^sy4[2:1]); assign od3 = y5;
  assign ov4 = (^sy4[2:1]); assign od4 = y5;
endmodule
