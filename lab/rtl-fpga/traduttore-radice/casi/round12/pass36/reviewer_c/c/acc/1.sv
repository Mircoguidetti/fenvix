module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [23:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [23:0] od1,
  output logic ov2,
  output logic [23:0] od2,
  output logic ov3,
  output logic [23:0] od3);
  logic [2:0] pv0; logic [2:0][23:0] pd0; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv0 <= 0; end else pv0 <= pv0 << 1 | iv0; end always @(posedge clk) pd0 <= {pd0[1:0], 24'(in0)};
  wire [23:0] nmq0 = pd0[2];
  logic [4:0] lz1; logic [23:0] nn1; wire [23:0] nx1 = nmq0[23:0]; always_comb begin lz1 = 24; for (int j=0;j<24;j++) if (nx1[j]) lz1 = 23-j; end assign nn1 = {nx1, nx1} >> (24 - lz1);
  (* ram_style = "block" *) logic [23:0] sm2 [3:0]; logic [1:0] wa2, ra2; logic [23:0] rq2, r22;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wa2 <= 0; else begin if (pv0[2]) wa2 <= wa2 + 1; end
  assign ra2 = cfg[4:3] ^ wa2;
  always @(posedge clk) begin for (int b=0;b<4;b++) if (pv0[2] & cfg[b]) sm2[wa2][b*6 +: 6] <= nn1[b*6 +: 6]; if (en2) rq2 <= sm2[ra2]; end
  always @(posedge clk) r22 <= rq2;
  logic [3:0] mk3; wire [3:0] rq3x = nn1[3:0]; wire [3:0] hi3 = rq3x & mk3; wire [3:0] pk3 = |hi3 ? hi3 : rq3x; logic [3:0] gt3; always_comb begin gt3 = '0; for (int j=3;j>=0;j--) if (pk3[j]) gt3 = 4'(1) << j; end always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk3 <= '1; else begin if (pv0[2] & |gt3) mk3 <= ~(gt3 | (gt3 - 1)); end
  logic [23:0] gq4; for (genvar g=0;g<1;g++) begin : cg4 logic l; wire gc; always @(*) if (~clk) l = pv0[2] | te; assign gc = clk & l; always_ff @(posedge gc) gq4[g*24 +: 24] <= rq2[g*24 +: 24] + 1; end
  logic [3:0][23:0] m5;
  logic [1:0] wp5, rp5; logic [2:0] n5; wire full5 = n5 == 4; wire ne5 = n5 != 0; wire pu5 = pv0[2] & ~full5; wire po5 = en2 & ne5;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp5 <= 0; else begin if (pu5) wp5 <= wp5 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp5 <= 0; else begin if (po5) rp5 <= rp5 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n5 <= '0; else begin n5 <= pu5 == po5 ? n5 : pu5 ? n5 + 1'b1 : n5 - 1'b1; end
  always @(posedge clk) if (pu5) m5[wp5] <= rq2;
  wire [23:0] nmq5 = m5[rp5];
  assign ov0 = pv0[2]; always_ff @(posedge clk) od0 <= nmq0;
  assign ov1 = pv0[2]; assign od1 = nn1;
  assign ov2 = ne5; assign od2 = nmq5;
  assign ov3 = ne5; always_ff @(posedge clk) od3 <= nmq5;
endmodule
