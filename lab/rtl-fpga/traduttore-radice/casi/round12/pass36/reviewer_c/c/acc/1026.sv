module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [23:0] in0,
  input logic iv1,
  input logic signed [15:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [2:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3,
  output logic ov4,
  output logic [15:0] od4,
  output logic ov5,
  output logic [19:0] od5,
  output logic ov6,
  output logic [19:0] od6);
  logic [2:0] mk0; wire [2:0] rq0x = in1[2:0]; wire [2:0] hi0 = rq0x & mk0; wire [2:0] pk0 = |hi0 ? hi0 : rq0x; logic [2:0] gt0; assign gt0 = pk0 & -pk0; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk0 <= '1; end else if (iv1 & |gt0) mk0 <= ~(gt0 | (gt0 - 1)); end
  typedef struct packed { logic [3:0] x; logic signed [4:0] y; logic signed [6:0] z; } t1; t1 [1:0] p1; t1 o1; always_ff @(posedge clk) begin if (iv1) p1 <= {p1[0], t1'(in1)}; o1.x <= p1[1].x + p1[0].y; o1.y <= p1[cfg[0]].y * p1[0].x; o1.z <= p1[0].x > p1[1].z ? p1[1].z : -p1[0].y; end
  logic [15:0] m2 [5];
  logic [2:0] wp2, rp2; logic [3:0] n2; wire full2 = n2 == 5; wire ne2 = n2 != 0; wire pu2 = iv1 & ~full2; wire po2 = en0 & ne2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp2 <= 0; else begin if (pu2) wp2 <= wp2 == 4 ? '0 : wp2 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp2 <= 0; else begin if (po2) rp2 <= rp2 == 4 ? '0 : rp2 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n2 <= '0; else begin n2 <= pu2 == po2 ? n2 : pu2 ? n2 + 1'b1 : n2 - 1'b1; end
  always @(posedge clk) if (pu2) m2[wp2] <= o1;
  wire [15:0] nmq2 = m2[rp2];
  (* ram_style = "block" *) logic [15:0] sm3 [32]; logic [4:0] wa3, ra3; logic [15:0] rq3, r23;
  always @(posedge clk) if (~rst_n) wa3 <= 0; else begin if (iv1) wa3 <= wa3 + 1; end
  assign ra3 = cfg[7:3] ^ wa3;
  always @(posedge clk) begin if (iv1) sm3[wa3] = o1; rq3 <= sm3[ra3]; end
  always @(posedge clk) r23 <= rq3;
  typedef struct packed { logic signed [6:0] x; logic signed [0:0] y; logic signed [7:0] z; } t4; t4 [1:0] p4; t4 o4; always_ff @(posedge clk) begin if (ne2) p4 <= {p4[0], t4'(nmq2)}; o4.x <= p4[1].x + p4[0].y; o4.y <= p4[cfg[0]].y + p4[0].x; o4.z <= p4[0].x > p4[1].z ? p4[1].z : -p4[0].y; end
  wire signed [15:0] x5 = o4; logic signed [3:0] y5; wire [2:0] sh5 = cfg[7:3];
  function automatic logic signed [3:0] fs5(input logic signed [15:0] q); if (q > 16'sd7) return 7; if (q < -16'sd8) return -8; return q; endfunction wire signed [15:0] z5 = (x5 >>> sh5) + $signed({1'b0, sh5 != 0 && x5[sh5 - 1]}); always_comb y5 = fs5(z5);
  logic [3:0] gq6; for (genvar g=0;g<2;g++) begin : cg6 logic l; wire gc; always_latch if (!clk) l = ne2 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq6[g*2 +: 2] <= g; else gq6[g*2 +: 2] <= y5[g*2 +: 2] ^ gq6[g*2 +: 2]; end
  logic signed [7:0] a7 [4]; logic [7:0] b7 [4]; logic signed [15:0] ac7 [4]; logic signed [19:0] s7;
  for (genvar g=0;g<4;g++) begin : mac7 assign a7[g] = o4[(g*8) % 9 +: 8]; assign b7[g] = cfg[g%8 +: 8]; always @(posedge clk) begin if (ne2 & en2) ac7[g] <= cfg[15] ? '0 : ac7[g] + ($signed(a7[g]) * $signed({1'b0, b7[g]})); if (!rst_n) ac7[g] <= '1; end end
  assign s7 = ac7[0] + ac7[1] + ac7[2] + ac7[3];
  assign ov0 = (|gt0); assign od0 = gt0;
  assign ov1 = iv1; assign od1 = o1;
  assign ov2 = ne2; assign od2 = nmq2;
  assign ov3 = ^rq3; always_ff @(posedge clk) od3 <= r23;
  assign ov4 = ne2; always_ff @(posedge clk) od4 <= o4;
  assign ov5 = ne2; assign od5 = s7;
  assign ov6 = ne2; assign od6 = s7;
endmodule
