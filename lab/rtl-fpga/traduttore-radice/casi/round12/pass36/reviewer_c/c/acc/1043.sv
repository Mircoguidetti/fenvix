module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [31:0] in0,
  input logic iv1,
  input logic signed [15:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [15:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [6:0] od2,
  output logic ov3,
  output logic [6:0] od3,
  output logic ov4,
  output logic [5:0] od4,
  output logic ov5,
  output logic [6:0] od5,
  output logic ov6,
  output logic [6:0] od6);
  logic [2:0][15:0] m0;
  logic [1:0] wp0, rp0; logic [2:0] n0; wire full0 = n0 == 3; wire ne0 = n0 != 0; wire pu0 = iv1 & ~full0; wire po0 = en2 & ne0;
  always @(posedge clk) if (~rst_n) wp0 <= 0; else begin if (pu0) wp0 <= wp0 == 2 ? '0 : wp0 + 1'b1; end
  always @(posedge clk) if (~rst_n) rp0 <= 0; else begin if (po0) rp0 <= rp0 == 2 ? '0 : rp0 + 1'b1; end
  always @(posedge clk) if (~rst_n) n0 <= '0; else begin n0 <= pu0 == po0 ? n0 : pu0 ? n0 + 1'b1 : n0 - 1'b1; end
  always @(posedge clk) if (pu0) m0[wp0] <= in1;
  wire [15:0] nmq0 = m0[rp0];
  (* ram_style = "block" *) logic [15:0] sm1 [15:0]; logic [3:0] wa1, ra1; logic [15:0] rq1, r21;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wa1 <= 0; else begin if (ne0) wa1 <= wa1 + 1; end
  assign ra1 = cfg[6:3] ^ wa1;
  always @(posedge clk) begin for (int b=0;b<4;b++) if (ne0 & cfg[b]) sm1[wa1][b*4 +: 4] <= nmq0[b*4 +: 4]; if (en0) rq1 <= sm1[ra1]; end
  always @(posedge clk) r21 <= rq1;
  typedef struct packed { logic signed [4:0] x; logic [9:0] y; logic [0:0] z; } t2; t2 [1:0] p2; t2 o2; always_ff @(posedge clk) begin if (iv1) p2 <= {p2[0], t2'(in1)}; o2.x <= p2[1].x + p2[0].y; o2.y <= p2[cfg[0]].y ^ p2[0].x; o2.z <= p2[0].x > p2[1].z ? p2[1].z : -p2[0].y; end
  wire signed [15:0] x3 = nmq0; logic signed [6:0] y3; wire [4:0] sh3 = cfg[7:3];
  wire signed [15:0] z3 = (x3 >>> sh3) + $signed({1'b0, sh3 != 0 && x3[sh3 - 1]}); always_comb if (z3 > 63) y3 = 63; else if (z3 < -64) y3 = {1'b1, {6{1'b0}}}; else y3 = z3[6:0];
  logic [5:0] gq5; for (genvar g=0;g<2;g++) begin : cg5 logic l; wire gc; always_latch if (!clk) l = ne0 | te; assign gc = clk & l; always_ff @(posedge gc) gq5[g*3 +: 3] <= y3[g*3 +: 3] + 1; end
  assign ov0 = ne0; assign od0 = nmq0;
  assign ov1 = iv1; assign od1 = o2;
  assign ov2 = ne0; assign od2 = y3;
  assign ov3 = ne0; assign od3 = y3;
  assign ov4 = ne0; always_ff @(posedge clk) od4 <= gq5;
  assign ov5 = ne0; assign od5 = y3;
  assign ov6 = ne0; assign od6 = y3;
endmodule
