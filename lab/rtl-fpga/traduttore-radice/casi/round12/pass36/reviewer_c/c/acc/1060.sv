module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [3:0] in0,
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
  logic [3:0] gq0; for (genvar g=0;g<1;g++) begin : cg0 logic l; wire gc; always @(*) if (~clk) l = iv0 | te; assign gc = clk & l; always_ff @(posedge gc) gq0[g*4 +: 4] <= in0[g*4 +: 4] + 1; end
  (* ram_style = "block" *) logic [3:0] sm2 [3:0]; logic [1:0] wa2, ra2; logic [3:0] rq2, r22;
  always @(posedge clk) if (~rst_n) wa2 <= 0; else begin if (iv0) wa2 <= wa2 + 1; end
  assign ra2 = cfg[4:3] ^ wa2;
  always @(posedge clk) if (iv0) sm2[wa2] <= in0; always @(posedge clk) if (en2) rq2 <= sm2[ra2];
  always @(posedge clk) r22 <= rq2;
  assign ov0 = iv0; assign od0 = gq0;
  assign ov1 = iv0; always_ff @(posedge clk) od1 <= in0;
  assign ov2 = ^rq2; always_ff @(posedge clk) od2 <= rq2;
  assign ov3 = ^rq2; assign od3 = rq2;
endmodule
