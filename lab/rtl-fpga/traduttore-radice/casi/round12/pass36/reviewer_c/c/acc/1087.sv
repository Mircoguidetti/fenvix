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
  output logic [7:0] od1,
  output logic ov2,
  output logic [15:0] od2);
  logic [3:0] a0 [4]; logic signed [3:0] b0 [4]; logic [23:0] ac0 [4]; logic signed [27:0] s0;
  for (genvar g=0;g<4;g++) begin : mac0 assign a0[g] = in0[(g*4) % 21 +: 4]; assign b0[g] = cfg[g%8 +: 4]; always @(posedge clk) if (~rst_n) ac0[g] <= 0; else begin if (iv0 & en0) ac0[g] <= cfg[15] ? '0 : ac0[g] - ((a0[g] * b0[g]) >>> cfg[2:0]); end end
  assign s0 = ac0[0] + ac0[1] + ac0[2] + ac0[3];
  (* ram_style = "block" *) logic [23:0] sm1 [3:0]; logic [1:0] wa1, ra1; logic [23:0] rq1, r21;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa1 <= 0; end else if (iv0) wa1 <= wa1 + 1; end
  assign ra1 = cfg[4:3];
  always @(posedge clk) begin for (int b=0;b<8;b++) if (iv0 & cfg[b]) sm1[wa1][b*3 +: 3] <= in0[b*3 +: 3]; if (en2) rq1 <= sm1[ra1]; end
  always @(posedge clk) r21 <= rq1;
  logic [3:0] lz2; logic [7:0] nn2; wire [7:0] nx2 = in0[7:0]; always_comb begin lz2 = 8; for (int j=0;j<8;j++) if (nx2[j]) lz2 = 7-j; end assign nn2 = {nx2, nx2} >> (8 - lz2);
  wire signed [23:0] x3 = rq1; logic signed [15:0] y3; wire [4:0] sh3 = cfg[7:3];
  wire signed [23:0] z3 = x3 >>> sh3; always_comb if (z3 > 32767) y3 = 32767; else if (z3 < -32768) y3 = {1'b1, {15{1'b0}}}; else y3 = z3[15:0];
  logic [4:0][15:0] m4;
  logic [2:0] wp4, rp4; logic [3:0] n4; wire full4 = n4 == 5; wire ne4 = n4 != 0; wire pu4 = ^rq1 & ~full4; wire po4 = en0 & ne4;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp4 <= 0; else begin if (pu4) wp4 <= wp4 == 4 ? '0 : wp4 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp4 <= 0; else begin if (po4) rp4 <= rp4 == 4 ? '0 : rp4 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n4 <= '0; else begin n4 <= pu4 == po4 ? n4 : pu4 ? n4 + 1'b1 : n4 - 1'b1; end
  always @(posedge clk) if (pu4) m4[wp4] <= y3;
  wire [15:0] nmq4 = m4[rp4];
  assign ov0 = (|s0[1:0]); assign od0 = s0;
  assign ov1 = iv0; assign od1 = nn2;
  assign ov2 = ne4; assign od2 = nmq4;
endmodule
