module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [23:0] in0,
  input logic iv1,
  input logic [15:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3,
  output logic ov4,
  output logic [15:0] od4,
  output logic ov5,
  output logic [15:0] od5);
  logic [4:0] lz0; logic [15:0] nn0; wire [15:0] nx0 = in0[15:0]; function automatic logic [4:0] fz0(input logic [15:0] x); fz0 = 16; for (int j=15;j>=0;j--) if (x[j]) return 15 - j; endfunction assign lz0 = fz0(nx0); assign nn0 = nx0 << lz0;
  logic [4:0] lz1; logic [15:0] nn1; wire [15:0] nx1 = nn0[15:0]; function automatic logic [4:0] fz1(input logic [15:0] x); fz1 = 16; for (int j=15;j>=0;j--) if (x[j]) return 15 - j; endfunction assign lz1 = fz1(nx1); assign nn1 = nx1 << lz1;
  logic [4:0] a2 [4]; logic signed [4:0] b2 [4]; logic [11:0] ac2 [4]; logic signed [15:0] s2;
  for (genvar g=0;g<4;g++) begin : mac2 assign a2[g] = nn0[(g*5) % 12 +: 5]; assign b2[g] = cfg[g%8 +: 5]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac2[g] <= 0; else begin if (iv0 & en1) ac2[g] <= cfg[15] ? '0 : ac2[g] + (cfg[4] ? a2[g] * b2[g] : a2[g] - b2[g]); end end
  always_comb begin s2 = '0; for (int j=0;j<4;j++) s2 += ac2[j]; end
  wire signed [15:0] x3 = nn0; logic signed [3:0] y3; wire [2:0] sh3 = cfg[7:3];
  wire signed [15:0] z3 = (x3 >>> sh3) + $signed({1'b0, sh3 != 0 && x3[sh3 - 1]}); assign y3 = (&z3[15:3] | ~|z3[15:3]) ? z3[3:0] : {z3[15], {3{~z3[15]}}};
  logic signed [4:0] a4 [8]; logic [4:0] b4 [8]; logic signed [11:0] ac4 [8]; logic signed [15:0] s4;
  for (genvar g=0;g<8;g++) begin : mac4 assign a4[g] = y3[(g*5) % 1 +: 4]; assign b4[g] = cfg[g%8 +: 5]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac4[g] <= '1; end else ac4[g] <= cfg[15] ? '0 : ac4[g] + ($signed(a4[g]) * $signed({1'b0, b4[g]})); end end
  assign s4 = ac4[0] + ac4[1] + ac4[2] + ac4[3] + ac4[4] + ac4[5] + ac4[6] + ac4[7];
  logic [15:0] m5 [2];
  logic [0:0] wp5, rp5; logic [1:0] n5; wire full5 = n5 == 2; wire ne5 = n5 != 0; wire pu5 = iv0 & ~full5; wire po5 = en1 & ne5;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp5 <= 0; else begin if (pu5) wp5 <= wp5 == 1 ? '0 : wp5 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp5 <= 0; else begin if (po5) rp5 <= rp5 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n5 <= '0; else begin n5 <= pu5 == po5 ? n5 : pu5 ? n5 + 1'b1 : n5 - 1'b1; end
  always @(posedge clk) if (pu5) m5[wp5] <= s4;
  wire [15:0] nmq5 = m5[rp5];
  logic [3:0] a6 [8]; logic signed [3:0] b6 [8]; logic [11:0] ac6 [8]; logic signed [15:0] s6;
  for (genvar g=0;g<8;g++) begin : mac6 assign a6[g] = nmq5[(g*4) % 13 +: 4]; assign b6[g] = cfg[g%8 +: 4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac6[g] <= '0; else begin if (ne5 & en2) ac6[g] <= cfg[15] ? '0 : ac6[g] - (cfg[4] ? a6[g] * b6[g] : a6[g] - b6[g]); end end
  always @* begin : acc6 integer j; s6 = ac6[0]; for (j=1;j<8;j=j+1) s6 = s6 + $signed(ac6[j]); end
  assign ov0 = iv0; assign od0 = nn0;
  assign ov1 = (|s2[1:0]); assign od1 = s2;
  assign ov2 = iv0; assign od2 = s4;
  assign ov3 = ne5; assign od3 = nmq5;
  assign ov4 = (|s6[1:0]); assign od4 = s6;
  assign ov5 = (|s6[1:0]); assign od5 = s6;
endmodule
