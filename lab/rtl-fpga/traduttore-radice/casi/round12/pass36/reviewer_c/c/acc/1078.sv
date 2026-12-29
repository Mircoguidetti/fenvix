module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [39:0] in0,
  input logic iv1,
  input logic [23:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [39:0] od1,
  output logic ov2,
  output logic [19:0] od2);
  (* ram_style = "block" *) logic [23:0] sm0 [8]; logic [2:0] wa0, ra0; logic [23:0] rq0, r20;
  always @(posedge clk) if (~rst_n) wa0 <= 0; else begin if (iv1) wa0 <= wa0 + 1; end
  assign ra0 = cfg[5:3];
  always @(posedge clk) if (iv1) begin if (cfg[0]) sm0[wa0][2:0] <= in1[2:0]; if (cfg[1]) sm0[wa0][5:3] <= in1[5:3]; if (cfg[2]) sm0[wa0][8:6] <= in1[8:6]; if (cfg[3]) sm0[wa0][11:9] <= in1[11:9]; if (cfg[4]) sm0[wa0][14:12] <= in1[14:12]; if (cfg[5]) sm0[wa0][17:15] <= in1[17:15]; if (cfg[6]) sm0[wa0][20:18] <= in1[20:18]; if (cfg[7]) sm0[wa0][23:21] <= in1[23:21]; end always @(posedge clk) if (en0) rq0 <= sm0[ra0];
  always @(posedge clk) r20 <= rq0;
  logic [39:0] gq1; for (genvar g=0;g<2;g++) begin : cg1 logic l; wire gc; always @(*) if (~clk) l = iv0 | te; assign gc = clk & l; always_ff @(posedge gc) gq1[g*20 +: 20] <= in0[g*20 +: 20] ^ gq1[g*20 +: 20]; end
  logic [3:0] pv2; logic [3:0][39:0] pd2; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv2 <= 0; end else if (en0) pv2 <= pv2 << 1 | iv0; end always @(posedge clk) if (en0) pd2 <= {pd2[2:0], 40'(gq1)};
  wire [39:0] nmq2 = pd2[3];
  logic signed [4:0] a3 [3]; logic [4:0] b3 [3]; logic signed [47:0] ac3 [3]; logic signed [51:0] s3;
  for (genvar g=0;g<3;g++) begin : mac3 assign a3[g] = rq0[(g*5) % 20 +: 5]; assign b3[g] = cfg[g%8 +: 5]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac3[g] <= 0; end else if (^rq0 & en1) ac3[g] <= cfg[15] ? '0 : ac3[g] + (cfg[4] ? a3[g] * b3[g] : a3[g] - b3[g]); end end
  assign s3 = ac3[0] + ac3[1] + ac3[2];
  logic [3:0][39:0] m4;
  logic [1:0] wp4, rp4; logic [2:0] n4; wire full4 = n4 == 4; wire ne4 = n4 != 0; wire pu4 = iv0 & ~full4; wire po4 = en2 & ne4;
  always @(posedge clk) if (~rst_n) wp4 <= 0; else begin if (pu4) wp4 <= wp4 == 3 ? '0 : wp4 + 1'b1; end
  always @(posedge clk) if (~rst_n) rp4 <= 0; else begin if (po4) rp4 <= rp4 == 3 ? '0 : rp4 + 1'b1; end
  always @(posedge clk) if (~rst_n) n4 <= '0; else begin n4 <= n4 + pu4 - po4; end
  always @(posedge clk) if (pu4) m4[wp4] <= gq1;
  wire [39:0] nmq4 = m4[rp4];
  logic [7:0] a5 [3]; logic [7:0] b5 [3]; logic [15:0] ac5 [3]; logic signed [19:0] s5;
  for (genvar g=0;g<3;g++) begin : mac5 assign a5[g] = s3[(g*8) % 45 +: 8]; assign b5[g] = cfg[g%8 +: 8]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac5[g] <= '0; else begin ac5[g] <= cfg[15] ? '0 : ac5[g] - (cfg[4] ? a5[g] * b5[g] : a5[g] - b5[g]); end end
  assign s5 = ac5[0] + ac5[1] + ac5[2];
  assign ov0 = ^rq0; assign od0 = rq0;
  assign ov1 = ne4; assign od1 = nmq4;
  assign ov2 = (|s5[1:0]); always_ff @(posedge clk) od2 <= s5;
endmodule
