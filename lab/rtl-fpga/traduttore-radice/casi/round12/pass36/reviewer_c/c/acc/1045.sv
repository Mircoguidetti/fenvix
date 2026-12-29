module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [3:0] in0,
  input logic iv1,
  input logic signed [63:0] in1,
  input logic iv2,
  input logic signed [8:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [8:0] od0,
  output logic ov1,
  output logic [8:0] od1,
  output logic ov2,
  output logic [8:0] od2,
  output logic ov3,
  output logic [7:0] od3,
  output logic ov4,
  output logic [7:0] od4,
  output logic ov5,
  output logic [7:0] od5,
  output logic ov6,
  output logic [7:0] od6);
  logic [8:0] m0 [8];
  logic [2:0] wp0, rp0; logic [3:0] n0; wire full0 = n0 == 8; wire ne0 = n0 != 0; wire pu0 = iv2 & ~full0; wire po0 = en2 & ne0;
  always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin wp0 <= 0; end else if (pu0) wp0 <= wp0 == 7 ? '0 : wp0 + 1'b1; end
  always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin rp0 <= 0; end else if (po0) rp0 <= rp0 == 7 ? '0 : rp0 + 1'b1; end
  always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin n0 <= '0; end else n0 <= pu0 == po0 ? n0 : pu0 ? n0 + 1'b1 : n0 - 1'b1; end
  always @(posedge ckb) if (pu0) m0[wp0] <= in2;
  wire [8:0] nmq0 = m0[rp0];
  (* ram_style = "block" *) logic [8:0] sm1 [7:0]; logic [2:0] wa1, ra1; logic [8:0] rq1, r21;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wa1 <= 0; else begin if (iv2) wa1 <= wa1 + 1; end
  assign ra1 = cfg[5:3];
  always @(posedge ckb) begin if (iv2) sm1[wa1] <= in2; if (en2) rq1 <= sm1[ra1]; end
  always @(posedge ckb) r21 <= rq1;
  logic tg2; logic [2:0] sy2; logic [8:0] hd2, cq2; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if (ne0) tg2 <= ~tg2; end always @(posedge ckb) if (ne0) hd2 <= nmq0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge clk) if (^sy2[2:1]) cq2 <= hd2;
  logic [7:0] gq3; for (genvar g=0;g<2;g++) begin : cg3 logic l; wire gc; always_latch begin if (ckb == 1'b0) l <= ne0 & cfg[g];  end assign gc = ckb & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq3[g*4 +: 4] <= g; else gq3[g*4 +: 4] <= nmq0[g*4 +: 4] ^ gq3[g*4 +: 4]; end
  logic [3:0] lz4; logic [7:0] nn4; wire [7:0] nx4 = cq2[7:0]; function automatic logic [3:0] fz4(input logic [7:0] x); fz4 = 8; for (int j=7;j>=0;j--) if (x[j]) return 7 - j; endfunction assign lz4 = fz4(nx4); assign nn4 = {nx4, nx4} >> (8 - lz4);
  logic [7:0] gq5; for (genvar g=0;g<4;g++) begin : cg5 logic l; wire gc; always_latch begin if (ckb == 1'b0) l <= ne0 & cfg[g];  end assign gc = ckb & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq5[g*2 +: 2] <= g; else gq5[g*2 +: 2] <= gq3[g*2 +: 2] ^ gq5[g*2 +: 2]; end
  assign ov0 = ne0; assign od0 = nmq0;
  assign ov1 = ^rq1; always_ff @(posedge ckb) od1 <= rq1;
  assign ov2 = (^sy2[2:1]); always_ff @(posedge clk) od2 <= cq2;
  assign ov3 = ne0; always_ff @(posedge ckb) od3 <= gq3;
  assign ov4 = (^sy2[2:1]); always_ff @(posedge clk) od4 <= nn4;
  assign ov5 = ne0; always_ff @(posedge ckb) od5 <= gq5;
  assign ov6 = ne0; always_ff @(posedge ckb) od6 <= gq5;
endmodule
