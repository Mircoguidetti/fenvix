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
  output logic [23:0] od0,
  output logic ov1,
  output logic [39:0] od1,
  output logic ov2,
  output logic [39:0] od2,
  output logic ov3,
  output logic [39:0] od3);
  logic signed [7:0] a0 [8]; logic signed [7:0] b0 [8]; logic signed [19:0] ac0 [8]; logic signed [23:0] s0;
  for (genvar g=0;g<8;g++) begin : mac0 assign a0[g] = in0[(g*8) % 33 +: 8]; assign b0[g] = cfg[g%8 +: 8]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac0[g] <= 0; end else ac0[g] <= cfg[15] ? '0 : ac0[g] - (a0[g] * b0[g]); end end
  always_comb begin s0 = '0; for (int j=0;j<8;j++) s0 += ac0[j]; end
  logic [3:0][39:0] m1;
  logic [1:0] wp1, rp1; logic [2:0] n1; wire full1 = n1 == 4; wire ne1 = n1 != 0; wire pu1 = iv0 & ~full1; wire po1 = en2 & ne1;
  always @(posedge clk) if (~rst_n) wp1 <= 0; else begin if (pu1) wp1 <= wp1 == 3 ? '0 : wp1 + 1'b1; end
  always @(posedge clk) if (~rst_n) rp1 <= 0; else begin if (po1) rp1 <= rp1 + 1; end
  always @(posedge clk) if (~rst_n) n1 <= '0; else begin n1 <= pu1 == po1 ? n1 : pu1 ? n1 + 1'b1 : n1 - 1'b1; end
  always @(posedge clk) if (pu1) m1[wp1] <= in0;
  wire [39:0] nmq1 = m1[rp1];
  (* ram_style = "block" *) logic [39:0] sm2 [0:31]; logic [4:0] wa2, ra2; logic [39:0] rq2, r22;
  always @(posedge clk) if (~rst_n) wa2 <= 0; else begin if (iv0) wa2 <= wa2 + 1; end
  assign ra2 = cfg[7:3] ^ wa2;
  always @(posedge clk) for (int b=0;b<4;b++) if (iv0 & cfg[b]) sm2[wa2][b*10 +: 10] <= in0[b*10 +: 10]; always @(posedge clk) if (en2) rq2 <= sm2[ra2];
  always @(posedge clk) r22 <= rq2;
  assign ov0 = (|s0[1:0]); assign od0 = s0;
  assign ov1 = ne1; always_ff @(posedge clk) od1 <= nmq1;
  assign ov2 = iv0; assign od2 = r22;
  assign ov3 = iv0; assign od3 = r22;
endmodule
