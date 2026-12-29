module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [127:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [127:0] od0,
  output logic ov1,
  output logic [127:0] od1);
  logic [127:0] gq0; for (genvar g=0;g<4;g++) begin : cg0 logic l; wire gc; always_latch begin if (ckb == 1'b0) l <= iv0 & cfg[g];  end assign gc = ckb & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq0[g*32 +: 32] <= g; else gq0[g*32 +: 32] <= in0[g*32 +: 32] + 1; end
  logic [127:0] gq1; for (genvar g=0;g<2;g++) begin : cg1 logic l; wire gc; always_latch if (!ckb) l = iv0 | te; assign gc = ckb & l; always_ff @(posedge gc) gq1[g*64 +: 64] <= gq0[g*64 +: 64] ^ gq1[g*64 +: 64]; end
  typedef struct packed { logic signed [25:0] x; logic signed [13:0] y; logic signed [87:0] z; } t2; t2 [1:0] p2; t2 o2; always_ff @(posedge ckb) begin if (iv0) p2 <= {p2[0], t2'(gq0)}; o2.x <= p2[1].x + p2[0].y; o2.y <= p2[cfg[0]].y ^ p2[0].x; o2.z <= p2[0].x > p2[1].z ? p2[1].z : -p2[0].y; end
  (* ram_style = "block" *) logic [127:0] sm3 [31:0]; logic [4:0] wa3, ra3; logic [127:0] rq3, r23;
  always_ff @(posedge ckb or negedge rst_n) if (!rst_n) wa3 <= 0; else begin if (iv0) wa3 <= wa3 + 1; end
  assign ra3 = cfg[7:3] ^ wa3;
  always @(posedge ckb) begin for (int b=0;b<8;b++) if (iv0 & cfg[b]) sm3[wa3][b*16 +: 16] <= gq0[b*16 +: 16]; if (en2) rq3 <= sm3[ra3]; end
  always @(posedge ckb) r23 <= rq3;
  assign ov0 = iv0; always_ff @(posedge ckb) od0 <= gq0;
  assign ov1 = iv0; assign od1 = rq3;
endmodule
