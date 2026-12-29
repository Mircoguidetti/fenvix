module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [31:0] in0,
  input logic iv1,
  input logic [39:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [31:0] od0,
  output logic ov1,
  output logic [27:0] od1,
  output logic ov2,
  output logic [31:0] od2,
  output logic ov3,
  output logic [31:0] od3,
  output logic ov4,
  output logic [31:0] od4);
  typedef enum logic [1:0] {I0, L0, X0, D0} st0_t; st0_t cs0, ns0; logic [3:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; unique case (cs0) I0: if (iv0) ns0 = L0; L0: ns0 = en0 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[3:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cs0 <= I0; else begin cs0 <= ns0; end always @(posedge clk) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [31:0] fd0; always @(posedge clk) if (cs0 inside {I0, L0}) fd0 <= in0; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  logic [7:0] a1 [3]; logic [7:0] b1 [3]; logic [23:0] ac1 [3]; logic signed [27:0] s1;
  for (genvar g=0;g<3;g++) begin : mac1 assign a1[g] = in1[(g*8) % 33 +: 8]; assign b1[g] = cfg[g%8 +: 8]; always @(posedge ckb) begin ac1[g] <= cfg[15] ? '0 : ac1[g] + (24'(a1[g]) * b1[g]); if (!rst_n) ac1[g] <= '0; end end
  always_comb begin s1 = '0; for (int j=0;j<3;j++) s1 += ac1[j]; end
  typedef struct packed { logic signed [11:0] x; logic signed [18:0] y; logic signed [8:0] z; } t2; t2 [1:0] p2; t2 o2; always_ff @(posedge ckb) begin if (iv1) p2 <= {p2[0], t2'(in1)}; o2.x <= p2[1].x + p2[0].y; o2.y <= p2[cfg[0]].y ^ p2[0].x; o2.z <= p2[0].x > p2[1].z ? p2[1].z : -p2[0].y; end
  (* ram_style = "block" *) logic [31:0] sm3 [15:0]; logic [3:0] wa3, ra3; logic [31:0] rq3, r23;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wa3 <= 0; else begin if (go0) wa3 <= wa3 + 1; end
  assign ra3 = cfg[6:3] ^ wa3;
  always @(posedge clk) if (go0) begin if (cfg[0]) sm3[wa3][3:0] <= fd0[3:0]; if (cfg[1]) sm3[wa3][7:4] <= fd0[7:4]; if (cfg[2]) sm3[wa3][11:8] <= fd0[11:8]; if (cfg[3]) sm3[wa3][15:12] <= fd0[15:12]; if (cfg[4]) sm3[wa3][19:16] <= fd0[19:16]; if (cfg[5]) sm3[wa3][23:20] <= fd0[23:20]; if (cfg[6]) sm3[wa3][27:24] <= fd0[27:24]; if (cfg[7]) sm3[wa3][31:28] <= fd0[31:28]; end always @(posedge ckb) if (en2) rq3 <= sm3[ra3];
  always @(posedge ckb) r23 <= rq3;
  logic [31:0] gq4; for (genvar g=0;g<4;g++) begin : cg4 logic l; wire gc; always @(*) if (~ckb) l = ^rq3 | te; assign gc = ckb & l; always_ff @(posedge gc) gq4[g*8 +: 8] <= r23[g*8 +: 8] + 1; end
  logic [2:0] pv5; logic [2:0][31:0] pd5; always_ff @(posedge ckb, negedge rst_n) begin if (rst_n == 1'b0) begin pv5 <= 0; end else pv5 <= pv5 << 1 | ^rq3; end always @(posedge ckb) pd5 <= {pd5[1:0], 32'(gq4)};
  wire [31:0] nmq5 = pd5[2];
  typedef struct packed { logic signed [12:0] x; logic signed [13:0] y; logic [4:0] z; } t6; t6 [1:0] p6; t6 o6; always_ff @(posedge ckb) begin if (^rq3) p6 <= {p6[0], t6'(r23)}; o6.x <= p6[1].x + p6[0].y; o6.y <= p6[cfg[0]].y * p6[0].x; o6.z <= p6[0].x > p6[1].z ? p6[1].z : -p6[0].y; end
  assign ov0 = go0; assign od0 = fd0;
  assign ov1 = (|s1[1:0]); always_ff @(posedge ckb) od1 <= s1;
  assign ov2 = ^rq3; assign od2 = r23;
  assign ov3 = ^rq3; always_ff @(posedge ckb) od3 <= gq4;
  assign ov4 = ^rq3; always_ff @(posedge ckb) od4 <= o6;
endmodule
