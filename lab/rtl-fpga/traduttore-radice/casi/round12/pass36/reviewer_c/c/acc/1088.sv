module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [63:0] in0,
  input logic iv1,
  input logic signed [8:0] in1,
  input logic iv2,
  input logic signed [31:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [8:0] od0,
  output logic ov1,
  output logic [8:0] od1);
  (* ram_style = "block" *) logic [8:0] sm0 [8]; logic [2:0] wa0, ra0; logic [8:0] rq0, r20;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wa0 <= 0; else begin if (iv1) wa0 <= wa0 + 1; end
  assign ra0 = cfg[5:3] ^ wa0;
  always @(posedge ckb) begin if (iv1) sm0[wa0] = in1; rq0 <= sm0[ra0]; end
  always @(posedge ckb) r20 <= rq0;
  logic [2:0] mk1; wire [2:0] rq1x = r20[2:0]; wire [2:0] hi1 = rq1x & mk1; wire [2:0] pk1 = |hi1 ? hi1 : rq1x; logic [2:0] gt1; assign gt1 = pk1 & (~pk1 + 1); always_ff @(posedge ckb or negedge rst_n) if (!rst_n) mk1 <= '1; else begin if (iv1 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  logic [8:0] gq2; for (genvar g=0;g<1;g++) begin : cg2 logic l; wire gc; always @(*) if (~ckb) l = iv1 | te; assign gc = ckb & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq2[g*9 +: 9] <= g; else gq2[g*9 +: 9] <= r20[g*9 +: 9] ; end
  assign ov0 = iv1; assign od0 = r20;
  assign ov1 = iv1; always_ff @(posedge ckb) od1 <= gq2;
endmodule
