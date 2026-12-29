module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [3:0] in0,
  input logic iv1,
  input logic [127:0] in1,
  input logic iv2,
  input logic [39:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [39:0] od0,
  output logic ov1,
  output logic [39:0] od1);
  (* ram_style = "block" *) logic [39:0] sm0 [0:15]; logic [3:0] wa0, ra0; logic [39:0] rq0, r20;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa0 <= 0; end else if (iv2) wa0 <= wa0 + 1; end
  assign ra0 = cfg[6:3] ^ wa0;
  always @(posedge clk) begin if (iv2) sm0[wa0] = in2; rq0 <= sm0[ra0]; end
  always @(posedge clk) r20 <= rq0;
  logic [39:0] gq1; for (genvar g=0;g<1;g++) begin : cg1 logic l; wire gc; always_latch if (!clk) l = iv2 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq1[g*40 +: 40] <= g; else gq1[g*40 +: 40] <= rq0[g*40 +: 40] ; end
  (* ram_style = "block" *) logic [39:0] sm2 [8]; logic [2:0] wa2, ra2; logic [39:0] rq2, r22;
  always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin wa2 <= 0; end else if (iv2) wa2 <= wa2 + 1; end
  assign ra2 = cfg[5:3] ^ wa2;
  always @(posedge clk) begin if (iv2) sm2[wa2] = in2; rq2 <= sm2[ra2]; end
  always @(posedge clk) r22 <= rq2;
  assign ov0 = iv2; always_ff @(posedge clk) od0 <= rq0;
  assign ov1 = ^rq2; always_ff @(posedge clk) od1 <= r22;
endmodule
