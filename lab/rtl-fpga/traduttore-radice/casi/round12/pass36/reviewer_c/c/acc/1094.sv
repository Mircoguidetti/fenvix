module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [71:0] in0,
  input logic iv1,
  input logic signed [3:0] in1,
  input logic iv2,
  input logic [71:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [3:0] od0,
  output logic ov1,
  output logic [3:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [3:0] od3);
  logic [3:0] gq0; for (genvar g=0;g<4;g++) begin : cg0 logic l; wire gc; always_latch begin if (ckb == 1'b0) l <= iv1 & cfg[g];  end assign gc = ckb & l; always_ff @(posedge gc) gq0[g*1 +: 1] <= in1[g*1 +: 1] ^ gq0[g*1 +: 1]; end
  logic [3:0] gq1; for (genvar g=0;g<2;g++) begin : cg1 logic l; wire gc; always_latch if (!ckb) l = iv1 | te; assign gc = ckb & l; always_ff @(posedge gc) gq1[g*2 +: 2] <= gq0[g*2 +: 2] ; end
  logic [1:0] pv2; logic [71:0] pd2 [2]; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) pv2 <= 0; else begin pv2 <= {pv2[0:0], iv2}; end always @(posedge ckb) begin pd2[0] <= in2; for (int j=1;j<2;j++) pd2[j] <= pd2[j-1]; end
  wire [71:0] nmq2 = pd2[1];
  logic [1:0][3:0] m3;
  logic [0:0] wp3, rp3; logic [1:0] n3; wire full3 = n3 == 2; wire ne3 = n3 != 0; wire pu3 = iv1 & ~full3; wire po3 = en0 & ne3;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wp3 <= 0; else begin if (pu3) wp3 <= wp3 + 1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) rp3 <= 0; else begin if (po3) rp3 <= rp3 == 1 ? '0 : rp3 + 1'b1; end
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) n3 <= '0; else begin n3 <= n3 + pu3 - po3; end
  always @(posedge ckb) if (pu3) m3[wp3] <= gq0;
  wire [3:0] nmq3 = m3[rp3];
  logic tg4; logic [2:0] sy4; logic [3:0] hd4, cq4; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg4 <= 0; else begin if (ne3) tg4 <= ~tg4; end always @(posedge ckb) if (ne3) hd4 <= nmq3; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy4 <= 0; else begin sy4 <= {sy4[1:0], tg4}; end always @(posedge ckb) if (^sy4[2:1]) cq4 <= hd4;
  assign ov0 = iv1; assign od0 = gq0;
  assign ov1 = iv1; assign od1 = gq1;
  assign ov2 = (^sy4[2:1]); assign od2 = cq4;
  assign ov3 = (^sy4[2:1]); always_ff @(posedge ckb) od3 <= cq4;
endmodule
