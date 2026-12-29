module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [71:0] in0,
  input logic iv1,
  input logic [63:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [63:0] od1,
  output logic ov2,
  output logic [63:0] od2,
  output logic ov3,
  output logic [4:0] od3);
  logic [63:0] gq0; for (genvar g=0;g<1;g++) begin : cg0 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= iv1 & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc) gq0[g*64 +: 64] <= in1[g*64 +: 64] ; end
  typedef struct packed { logic [3:0] x; logic signed [32:0] y; logic [26:0] z; } t1; t1 [1:0] p1; t1 o1; always_ff @(posedge clk) begin if (iv1) p1 <= {p1[0], t1'(in1)}; o1.x <= p1[1].x + p1[0].y; o1.y <= p1[cfg[0]].y ^ p1[0].x; o1.z <= p1[0].x > p1[1].z ? p1[1].z : -p1[0].y; end
  logic [63:0] m2 [3];
  logic [1:0] wp2, rp2; logic [2:0] n2; wire full2 = n2 == 3; wire ne2 = n2 != 0; wire pu2 = iv1 & ~full2; wire po2 = en0 & ne2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp2 <= 0; else begin if (pu2) wp2 <= wp2 == 2 ? '0 : wp2 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp2 <= 0; else begin if (po2) rp2 <= rp2 == 2 ? '0 : rp2 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n2 <= '0; else begin n2 <= pu2 == po2 ? n2 : pu2 ? n2 + 1'b1 : n2 - 1'b1; end
  always @(posedge clk) if (pu2) m2[wp2] <= in1;
  wire [63:0] nmq2 = m2[rp2];
  logic tg3; logic [2:0] sy3; logic [63:0] hd3, cq3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg3 <= 0; else begin if (iv1) tg3 <= ~tg3; end always @(posedge clk) if (iv1) hd3 <= o1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy3 <= 0; else begin sy3 <= {sy3[1:0], tg3}; end always @(posedge clk) if (^sy3[2:1]) cq3 <= hd3;
  logic [4:0] mk4; wire [4:0] rq4x = cq3[4:0]; wire [4:0] hi4 = rq4x & mk4; wire [4:0] pk4 = |hi4 ? hi4 : rq4x; logic [4:0] gt4; assign gt4 = pk4 & -pk4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk4 <= '1; else begin if ((^sy3[2:1]) & |gt4) mk4 <= ~(gt4 | (gt4 - 1)); end
  assign ov0 = iv1; assign od0 = gq0;
  assign ov1 = iv1; assign od1 = o1;
  assign ov2 = ne2; always_ff @(posedge clk) od2 <= nmq2;
  assign ov3 = (|gt4); always_ff @(posedge clk) od3 <= gt4;
endmodule
