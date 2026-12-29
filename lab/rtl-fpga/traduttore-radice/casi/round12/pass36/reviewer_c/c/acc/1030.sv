module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [127:0] in0,
  input logic iv1,
  input logic [63:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [127:0] od0,
  output logic ov1,
  output logic [27:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3);
  (* ram_style = "block" *) logic [127:0] sm0 [4]; logic [1:0] wa0, ra0; logic [127:0] rq0, r20;
  always @(posedge clk) if (~rst_n) wa0 <= 0; else begin if (iv0) wa0 <= wa0 + 1; end
  assign ra0 = cfg[4:3] ^ wa0;
  always @(posedge clk) begin if (iv0) sm0[wa0] <= in0; if (en1) rq0 <= sm0[ra0]; end
  always @(posedge clk) r20 <= rq0;
  logic [3:0] a1 [3]; logic [3:0] b1 [3]; logic [23:0] ac1 [3]; logic signed [27:0] s1;
  for (genvar g=0;g<3;g++) begin : mac1 assign a1[g] = in0[(g*4) % 125 +: 4]; assign b1[g] = cfg[g%8 +: 4]; always @(posedge clk) begin if (iv0) ac1[g] <= cfg[15] ? '0 : ac1[g] + ($signed(a1[g]) * $signed({1'b0, b1[g]})); if (!rst_n) ac1[g] <= '0; end end
  always_comb begin s1 = '0; for (int j=0;j<3;j++) s1 += ac1[j]; end
  wire signed [127:0] x2 = r20; logic signed [15:0] y2; wire [2:0] sh2 = cfg[7:3];
  wire signed [127:0] z2 = x2 >>> sh2; assign y2 = (&z2[127:15] | ~|z2[127:15]) ? z2[15:0] : {z2[127], {15{~z2[127]}}};
  logic [27:0] gq3; for (genvar g=0;g<4;g++) begin : cg3 logic l; wire gc; always @(*) if (~clk) l = (|s1[1:0]) | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq3[g*7 +: 7] <= g; else gq3[g*7 +: 7] <= s1[g*7 +: 7] + 1; end
  logic [4:0][15:0] m4;
  logic [2:0] wp4, rp4; logic [3:0] n4; wire full4 = n4 == 5; wire ne4 = n4 != 0; wire pu4 = iv0 & ~full4; wire po4 = en0 & ne4;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wp4 <= 0; end else if (pu4) wp4 <= wp4 == 4 ? '0 : wp4 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin rp4 <= 0; end else if (po4) rp4 <= rp4 == 4 ? '0 : rp4 + 1'b1; end
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin n4 <= '0; end else n4 <= n4 + pu4 - po4; end
  always @(posedge clk) if (pu4) m4[wp4] <= y2;
  wire [15:0] nmq4 = m4[rp4];
  typedef enum logic [2:0] {I5=3, L5=5, X5=0, D5=6} st5_t; st5_t cs5, ns5; logic [4:0] ct5; logic go5; always_comb begin ns5 = cs5; go5 = 1'b0; priority case (cs5) I5: if (iv0) ns5 = L5; L5: ns5 = en2 ? X5 : L5; X5: begin go5 = 1; if (ct5 == cfg[4:0]) ns5 = D5; end D5: ns5 = I5; default: ns5 = I5; endcase end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin cs5 <= I5; end else cs5 <= ns5; end always @(posedge clk) if (cs5 == I5) ct5 <= 0; else if (go5) ct5 <= ct5 + 1; logic [15:0] fd5; always @(posedge clk) if (cs5 inside {I5, L5}) fd5 <= y2; else if (go5) fd5 <= {fd5[0], fd5} >> 1;
  assign ov0 = iv0; assign od0 = r20;
  assign ov1 = (|s1[1:0]); always_ff @(posedge clk) od1 <= s1;
  assign ov2 = ne4; always_ff @(posedge clk) od2 <= nmq4;
  assign ov3 = go5; assign od3 = fd5;
endmodule
