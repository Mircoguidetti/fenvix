module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [8:0] in0,
  input logic iv1,
  input logic signed [7:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [8:0] od0,
  output logic ov1,
  output logic [7:0] od1);
  logic [8:0] gq0; for (genvar g=0;g<1;g++) begin : cg0 logic l; wire gc; always_latch if (!ckb) l = iv0 | te; assign gc = ckb & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq0[g*9 +: 9] <= g; else gq0[g*9 +: 9] <= in0[g*9 +: 9] ^ gq0[g*9 +: 9]; end
  (* ram_style = "block" *) logic [7:0] sm1 [0:7]; logic [2:0] wa1, ra1; logic [7:0] rq1, r21;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa1 <= 0; end else if (iv1) wa1 <= wa1 + 1; end
  assign ra1 = cfg[5:3] ^ wa1;
  always @(posedge clk) begin for (int b=0;b<8;b++) if (iv1 & cfg[b]) sm1[wa1][b*1 +: 1] <= in1[b*1 +: 1]; if (en0) rq1 <= sm1[ra1]; end
  always @(posedge clk) r21 <= rq1;
  logic tg2; logic [2:0] sy2; logic [7:0] hd2, cq2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg2 <= 0; else begin if (iv1) tg2 <= ~tg2; end always @(posedge clk) if (iv1) hd2 <= rq1; always_ff @(posedge ckb or negedge rst_n) if (!rst_n) sy2 <= 0; else begin sy2 <= {sy2[1:0], tg2}; end always @(posedge ckb) if (^sy2[2:1]) cq2 <= hd2;
  assign ov0 = iv0; assign od0 = gq0;
  assign ov1 = (^sy2[2:1]); assign od1 = cq2;
endmodule
