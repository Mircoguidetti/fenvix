module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [31:0] in0,
  input logic iv1,
  input logic [8:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [8:0] od0,
  output logic ov1,
  output logic [36:0] od1,
  output logic ov2,
  output logic [8:0] od2,
  output logic ov3,
  output logic [8:0] od3,
  output logic ov4,
  output logic [51:0] od4,
  output logic ov5,
  output logic [36:0] od5,
  output logic ov6,
  output logic [36:0] od6);
  logic [2:0][8:0] m0;
  logic [1:0] wp0, rp0; logic [2:0] n0; wire full0 = n0 == 3; wire ne0 = n0 != 0; wire pu0 = iv1 & ~full0; wire po0 = en0 & ne0;
  always @(posedge clk) if (~rst_n) wp0 <= 0; else begin if (pu0) wp0 <= wp0 == 2 ? '0 : wp0 + 1'b1; end
  always @(posedge clk) if (~rst_n) rp0 <= 0; else begin if (po0) rp0 <= rp0 == 2 ? '0 : rp0 + 1'b1; end
  always @(posedge clk) if (~rst_n) n0 <= '0; else begin n0 <= n0 + pu0 - po0; end
  always @(posedge clk) if (pu0) m0[wp0] <= in1;
  wire [8:0] nmq0 = m0[rp0];
  logic [3:0] a1 [4]; logic signed [3:0] b1 [4]; logic [32:0] ac1 [4]; logic signed [36:0] s1;
  for (genvar g=0;g<4;g++) begin : mac1 assign a1[g] = in1[(g*4) % 6 +: 4]; assign b1[g] = cfg[g%8 +: 4]; always @(posedge clk) begin if (iv1 & en0) ac1[g] <= cfg[15] ? '0 : ac1[g] + ($signed(a1[g]) * $signed({1'b0, b1[g]})); if (!rst_n) ac1[g] <= 0; end end
  always_comb begin s1 = '0; for (int j=0;j<4;j++) s1 += ac1[j]; end
  logic tg3; logic [2:0] sy3; logic [8:0] hd3, cq3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg3 <= 0; else begin if (iv1) tg3 <= ~tg3; end always @(posedge clk) if (iv1) hd3 <= in1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy3 <= 0; else begin sy3 <= {sy3[1:0], tg3}; end always @(posedge clk) if (^sy3[2:1]) cq3 <= hd3;
  logic [4:0] a4 [2]; logic [4:0] b4 [2]; logic [47:0] ac4 [2]; logic signed [51:0] s4;
  for (genvar g=0;g<2;g++) begin : mac4 assign a4[g] = s1[(g*5) % 33 +: 5]; assign b4[g] = cfg[g%8 +: 5]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac4[g] <= 0; end else if ((|s1[1:0]) & en2) ac4[g] <= cfg[15] ? '0 : ac4[g] - (48'(a4[g]) * b4[g]); end end
  assign s4 = ac4[0] + ac4[1];
  logic tg5; logic [2:0] sy5; logic [51:0] hd5, cq5; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg5 <= 0; else begin if ((|s4[1:0])) tg5 <= ~tg5; end always @(posedge clk) if ((|s4[1:0])) hd5 <= s4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy5 <= 0; else begin sy5 <= {sy5[1:0], tg5}; end always @(posedge clk) if (^sy5[2:1]) cq5 <= hd5;
  logic [7:0] mk6; wire [7:0] rq6x = s4[7:0]; wire [7:0] hi6 = rq6x & mk6; wire [7:0] pk6 = |hi6 ? hi6 : rq6x; logic [7:0] gt6; assign gt6 = pk6 & (~pk6 + 1); always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk6 <= '1; else begin if ((|s4[1:0]) & |gt6) mk6 <= ~(gt6 | (gt6 - 1)); end
  logic [7:0] a7 [4]; logic signed [7:0] b7 [4]; logic [32:0] ac7 [4]; logic signed [36:0] s7;
  for (genvar g=0;g<4;g++) begin : mac7 assign a7[g] = cq5[(g*8) % 45 +: 8]; assign b7[g] = cfg[g%8 +: 8]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac7[g] <= '1; end else if ((^sy5[2:1])) ac7[g] <= cfg[15] ? '0 : ac7[g] + ((a7[g] * b7[g]) >>> cfg[2:0]); end end
  assign s7 = ac7[0] + ac7[1] + ac7[2] + ac7[3];
  assign ov0 = ne0; assign od0 = nmq0;
  assign ov1 = (|s1[1:0]); always_ff @(posedge clk) od1 <= s1;
  assign ov2 = iv1; assign od2 = in1;
  assign ov3 = (^sy3[2:1]); assign od3 = cq3;
  assign ov4 = (^sy5[2:1]); always_ff @(posedge clk) od4 <= cq5;
  assign ov5 = (|s7[1:0]); assign od5 = s7;
  assign ov6 = (|s7[1:0]); assign od6 = s7;
endmodule
