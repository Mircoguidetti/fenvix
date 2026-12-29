module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [39:0] in0,
  input logic iv1,
  input logic [8:0] in1,
  input logic iv2,
  input logic signed [23:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [3:0] od0,
  output logic ov1,
  output logic [8:0] od1,
  output logic ov2,
  output logic [23:0] od2,
  output logic ov3,
  output logic [23:0] od3,
  output logic ov4,
  output logic [23:0] od4);
  wire signed [8:0] x0 = in1; logic signed [3:0] y0; wire [3:0] sh0 = cfg[7:3];
  wire signed [8:0] z0 = x0 >>> sh0; assign y0 = (&z0[8:3] | ~|z0[8:3]) ? z0[3:0] : {z0[8], {3{~z0[8]}}};
  (* ram_style = "block" *) logic [8:0] sm1 [31:0]; logic [4:0] wa1, ra1; logic [8:0] rq1, r21;
  always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin wa1 <= 0; end else if (iv1) wa1 <= wa1 + 1; end
  assign ra1 = cfg[7:3];
  always @(posedge ckb) if (iv1) sm1[wa1] <= in1; always @(posedge clk) if (en0) rq1 <= sm1[ra1];
  always @(posedge clk) r21 <= rq1;
  logic [7:0] a2 [4]; logic [7:0] b2 [4]; logic [19:0] ac2 [4]; logic signed [23:0] s2;
  for (genvar g=0;g<4;g++) begin : mac2 assign a2[g] = y0[(g*8) % 1 +: 4]; assign b2[g] = cfg[g%8 +: 8]; always @(posedge ckb) if (~rst_n) ac2[g] <= '1; else begin if (iv1 & en0) ac2[g] <= cfg[15] ? '0 : ac2[g] - (cfg[4] ? a2[g] * b2[g] : a2[g] - b2[g]); end end
  always_comb begin s2 = '0; for (int j=0;j<4;j++) s2 += ac2[j]; end
  logic [23:0] m3 [5];
  logic [2:0] wp3, rp3; logic [3:0] n3; wire full3 = n3 == 5; wire ne3 = n3 != 0; wire pu3 = iv1 & ~full3; wire po3 = en2 & ne3;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wp3 <= 0; else begin if (pu3) wp3 <= wp3 == 4 ? '0 : wp3 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) rp3 <= 0; else begin if (po3) rp3 <= rp3 == 4 ? '0 : rp3 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) n3 <= '0; else begin n3 <= pu3 == po3 ? n3 : pu3 ? n3 + 1'b1 : n3 - 1'b1; end
  always @(posedge ckb) if (pu3) m3[wp3] <= s2;
  wire [23:0] nmq3 = m3[rp3];
  assign ov0 = iv1; assign od0 = y0;
  assign ov1 = iv1; always_ff @(posedge clk) od1 <= rq1;
  assign ov2 = iv1; assign od2 = s2;
  assign ov3 = ne3; always_ff @(posedge ckb) od3 <= nmq3;
  assign ov4 = ne3; assign od4 = nmq3;
endmodule
