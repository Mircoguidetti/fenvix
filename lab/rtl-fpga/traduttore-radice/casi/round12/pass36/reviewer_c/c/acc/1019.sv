module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [7:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [7:0] od1,
  output logic ov2,
  output logic [7:0] od2,
  output logic ov3,
  output logic [7:0] od3,
  output logic ov4,
  output logic [23:0] od4,
  output logic ov5,
  output logic [7:0] od5,
  output logic ov6,
  output logic [7:0] od6,
  output logic ov7,
  output logic [7:0] od7);
  logic [7:0] gq0; for (genvar g=0;g<2;g++) begin : cg0 logic l; wire gc; always @(*) if (~clk) l = iv0 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq0[g*4 +: 4] <= g; else gq0[g*4 +: 4] <= in0[g*4 +: 4] ; end
  logic [3:0] lz1; logic [7:0] nn1; wire [7:0] nx1 = gq0[7:0]; always_comb begin lz1 = 8; for (int j=0;j<8;j++) if (nx1[j]) lz1 = 7-j; end assign nn1 = nx1 << lz1 >> cfg[1:0];
  logic [2:0] pv2; logic [2:0][7:0] pd2; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv2 <= 0; end else pv2 <= pv2 << 1 | iv0; end always @(posedge clk) pd2 <= {pd2[1:0], 8'(gq0)};
  wire [7:0] nmq2 = pd2[2];
  logic [7:0] mk3; wire [7:0] rq3x = gq0[7:0]; wire [7:0] hi3 = rq3x & mk3; wire [7:0] pk3 = |hi3 ? hi3 : rq3x; logic [7:0] gt3; always_comb begin gt3 = '0; for (int j=7;j>=0;j--) if (pk3[j]) gt3 = 8'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk3 <= '1; end else if (iv0 & |gt3) mk3 <= ~(gt3 | (gt3 - 1)); end
  logic signed [7:0] a4 [2]; logic [7:0] b4 [2]; logic signed [19:0] ac4 [2]; logic signed [23:0] s4;
  for (genvar g=0;g<2;g++) begin : mac4 assign a4[g] = gt3[(g*8) % 1 +: 8]; assign b4[g] = cfg[g%8 +: 8]; always @(posedge clk) begin if ((|gt3) & en2) ac4[g] <= cfg[15] ? '0 : ac4[g] - (a4[g] * b4[g]); if (!rst_n) ac4[g] <= 0; end end
  assign s4 = ac4[0] + ac4[1];
  (* ram_style = "block" *) logic [7:0] sm5 [0:31]; logic [4:0] wa5, ra5; logic [7:0] rq5, r25;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa5 <= 0; end else if ((|gt3)) wa5 <= wa5 + 1; end
  assign ra5 = cfg[7:3] ^ wa5;
  always @(posedge clk) begin if ((|gt3)) sm5[wa5] <= gt3; if (en0) rq5 <= sm5[ra5]; end
  always @(posedge clk) r25 <= rq5;
  logic [3:0] pv6; logic [7:0] pd6 [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv6 <= 0; else begin pv6 <= {pv6[2:0], (|gt3)}; end always @(posedge clk) begin pd6[0] <= rq5; for (int j=1;j<4;j++) pd6[j] <= pd6[j-1]; end
  wire [7:0] nmq6 = pd6[3];
  assign ov0 = iv0; assign od0 = gq0;
  assign ov1 = iv0; assign od1 = nn1;
  assign ov2 = pv2[2]; always_ff @(posedge clk) od2 <= nmq2;
  assign ov3 = (|gt3); assign od3 = gt3;
  assign ov4 = (|gt3); assign od4 = s4;
  assign ov5 = (|gt3); assign od5 = rq5;
  assign ov6 = pv6[3]; always_ff @(posedge clk) od6 <= nmq6;
  assign ov7 = pv6[3]; assign od7 = nmq6;
endmodule
