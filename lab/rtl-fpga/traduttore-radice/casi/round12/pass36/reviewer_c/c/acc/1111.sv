module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [8:0] in0,
  input logic iv1,
  input logic [7:0] in1,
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
  output logic [51:0] od4,
  output logic ov5,
  output logic [7:0] od5,
  output logic ov6,
  output logic [51:0] od6);
  logic [3:0] pv0; logic [7:0] pd0 [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv0 <= 0; else begin if (en0) pv0 <= {pv0[2:0], iv1}; end always @(posedge clk) if (en0) begin pd0[0] <= in1; for (int j=1;j<4;j++) pd0[j] <= pd0[j-1]; end
  wire [7:0] nmq0 = pd0[3];
  logic [3:0][7:0] m1;
  logic [1:0] wp1, rp1; logic [2:0] n1; wire full1 = n1 == 4; wire ne1 = n1 != 0; wire pu1 = pv0[3] & ~full1; wire po1 = en1 & ne1;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp1 <= 0; else begin if (pu1) wp1 <= wp1 == 3 ? '0 : wp1 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp1 <= 0; else begin if (po1) rp1 <= rp1 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n1 <= '0; else begin n1 <= n1 + pu1 - po1; end
  always @(posedge clk) if (pu1) m1[wp1] <= nmq0;
  wire [7:0] nmq1 = m1[rp1];
  logic [7:0] mk2; wire [7:0] rq2x = nmq1[7:0]; wire [7:0] hi2 = rq2x & mk2; wire [7:0] pk2 = |hi2 ? hi2 : rq2x; logic [7:0] gt2; always_comb begin gt2 = '0; for (int j=7;j>=0;j--) if (pk2[j]) gt2 = 8'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk2 <= '1; end else if (ne1 & |gt2) mk2 <= ~(gt2 | (gt2 - 1)); end
  logic [7:0] m3 [2];
  logic [0:0] wp3, rp3; logic [1:0] n3; wire full3 = n3 == 2; wire ne3 = n3 != 0; wire pu3 = (|gt2) & ~full3; wire po3 = en1 & ne3;
  always @(posedge clk) if (~rst_n) wp3 <= 0; else begin if (pu3) wp3 <= wp3 + 1; end
  always @(posedge clk) if (~rst_n) rp3 <= 0; else begin if (po3) rp3 <= rp3 + 1; end
  always @(posedge clk) if (~rst_n) n3 <= '0; else begin n3 <= n3 + pu3 - po3; end
  always @(posedge clk) if (pu3) m3[wp3] <= gt2;
  wire [7:0] nmq3 = m3[rp3];
  logic signed [7:0] a4 [3]; logic [7:0] b4 [3]; logic signed [47:0] ac4 [3]; logic signed [51:0] s4;
  for (genvar g=0;g<3;g++) begin : mac4 assign a4[g] = nmq3[(g*8) % 1 +: 8]; assign b4[g] = cfg[g%8 +: 8]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac4[g] <= '0; end else if (ne3) ac4[g] <= cfg[15] ? '0 : ac4[g] + (cfg[4] ? a4[g] * b4[g] : a4[g] - b4[g]); end end
  always_comb begin s4 = '0; for (int j=0;j<3;j++) s4 += ac4[j]; end
  typedef enum logic [3:0] {I5=1, L5=2, X5=4, D5=8} st5_t; st5_t cs5, ns5; logic [4:0] ct5; logic go5; always_comb begin ns5 = cs5; go5 = 1'b0; priority case (cs5) I5: if (ne3) ns5 = L5; L5: ns5 = en0 ? X5 : L5; X5: begin go5 = 1; if (ct5 == cfg[4:0]) ns5 = D5; end D5: ns5 = I5; default: ns5 = I5; endcase end always @(posedge clk) if (~rst_n) cs5 <= I5; else begin cs5 <= ns5; end always @(posedge clk) if (cs5 == I5) ct5 <= 0; else if (go5) ct5 <= ct5 + 1; logic [7:0] fd5; always @(posedge clk) if (cs5 inside {I5, L5}) fd5 <= nmq3; else if (go5) fd5 <= {fd5[0], fd5} >> 1;
  (* ram_style = "block" *) logic [51:0] sm6 [8]; logic [2:0] wa6, ra6; logic [51:0] rq6, r26;
  always @(posedge clk) if (~rst_n) wa6 <= 0; else begin if ((|s4[1:0])) wa6 <= wa6 + 1; end
  assign ra6 = cfg[5:3];
  always @(posedge clk) if ((|s4[1:0])) sm6[wa6] <= s4; always @(posedge clk) if (en0) rq6 <= sm6[ra6];
  always @(posedge clk) r26 <= rq6;
  assign ov0 = pv0[3]; assign od0 = nmq0;
  assign ov1 = ne1; assign od1 = nmq1;
  assign ov2 = (|gt2); assign od2 = gt2;
  assign ov3 = ne3; assign od3 = nmq3;
  assign ov4 = (|s4[1:0]); always_ff @(posedge clk) od4 <= s4;
  assign ov5 = go5; assign od5 = fd5;
  assign ov6 = ^rq6; assign od6 = rq6;
endmodule
