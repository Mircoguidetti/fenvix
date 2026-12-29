module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [39:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [39:0] od0,
  output logic ov1,
  output logic [27:0] od1,
  output logic ov2,
  output logic [36:0] od2,
  output logic ov3,
  output logic [36:0] od3,
  output logic ov4,
  output logic [36:0] od4,
  output logic ov5,
  output logic [7:0] od5,
  output logic ov6,
  output logic [15:0] od6);
  logic tg0; logic [2:0] sy0; logic [39:0] hd0, cq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg0 <= 0; else begin if (iv0) tg0 <= ~tg0; end always @(posedge clk) if (iv0) hd0 <= in0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy0 <= 0; else begin sy0 <= {sy0[1:0], tg0}; end always @(posedge clk) if (^sy0[2:1]) cq0 <= hd0;
  logic signed [4:0] a1 [2]; logic signed [4:0] b1 [2]; logic signed [23:0] ac1 [2]; logic signed [27:0] s1;
  for (genvar g=0;g<2;g++) begin : mac1 assign a1[g] = in0[(g*5) % 36 +: 5]; assign b1[g] = cfg[g%8 +: 5]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac1[g] <= 0; else begin if (iv0) ac1[g] <= cfg[15] ? '0 : ac1[g] + (a1[g] * b1[g]); end end
  always @* begin : acc1 integer j; s1 = ac1[0]; for (j=1;j<2;j=j+1) s1 = s1 + $signed(ac1[j]); end
  logic signed [3:0] a2 [3]; logic [3:0] b2 [3]; logic signed [32:0] ac2 [3]; logic signed [36:0] s2;
  for (genvar g=0;g<3;g++) begin : mac2 assign a2[g] = cq0[(g*4) % 37 +: 4]; assign b2[g] = cfg[g%8 +: 4]; always @(posedge clk) begin if ((^sy0[2:1]) & en0) ac2[g] <= cfg[15] ? '0 : ac2[g] - (a2[g] * b2[g]); if (!rst_n) ac2[g] <= '0; end end
  always @* begin : acc2 integer j; s2 = ac2[0]; for (j=1;j<3;j=j+1) s2 = s2 + $signed(ac2[j]); end
  logic [1:0] pv3; logic [36:0] pd3 [2]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv3 <= 0; else begin pv3 <= {pv3[0:0], (^sy0[2:1])}; end always @(posedge clk) begin pd3[0] <= s2; for (int j=1;j<2;j++) pd3[j] <= pd3[j-1]; end
  wire [36:0] nmq3 = pd3[1];
  (* ram_style = "block" *) logic [36:0] sm4 [32]; logic [4:0] wa4, ra4; logic [36:0] rq4, r24;
  always @(posedge clk) if (~rst_n) wa4 <= 0; else begin if (pv3[1]) wa4 <= wa4 + 1; end
  assign ra4 = cfg[7:3] ^ wa4;
  always @(posedge clk) if (pv3[1]) sm4[wa4] <= nmq3; always @(posedge clk) if (en0) rq4 <= sm4[ra4];
  always @(posedge clk) r24 <= rq4;
  logic [7:0] mk5; wire [7:0] rq5x = nmq3[7:0]; wire [7:0] hi5 = rq5x & mk5; wire [7:0] pk5 = |hi5 ? hi5 : rq5x; logic [7:0] gt5; always_comb begin gt5 = '0; for (int j=7;j>=0;j--) if (pk5[j]) gt5 = 8'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk5 <= '1; end else if (pv3[1] & |gt5) mk5 <= ~(gt5 | (gt5 - 1)); end
  wire signed [36:0] x6 = nmq3; logic signed [15:0] y6; wire [2:0] sh6 = cfg[7:3];
  wire signed [36:0] z6 = (x6 + (sh6 == 0 ? 0 : (37'sd1 <<< (sh6 - 1)))) >>> sh6; always_comb if (z6 > 32767) y6 = 32767; else if (z6 < -32768) y6 = {1'b1, {15{1'b0}}}; else y6 = z6[15:0];
  assign ov0 = (^sy0[2:1]); assign od0 = cq0;
  assign ov1 = iv0; always_ff @(posedge clk) od1 <= s1;
  assign ov2 = (^sy0[2:1]); assign od2 = s2;
  assign ov3 = pv3[1]; assign od3 = nmq3;
  assign ov4 = ^rq4; always_ff @(posedge clk) od4 <= rq4;
  assign ov5 = (|gt5); always_ff @(posedge clk) od5 <= gt5;
  assign ov6 = pv3[1]; assign od6 = y6;
endmodule
