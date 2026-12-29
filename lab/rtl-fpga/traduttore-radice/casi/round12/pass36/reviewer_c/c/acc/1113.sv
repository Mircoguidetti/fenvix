module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [7:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [2:0] od1,
  output logic ov2,
  output logic [7:0] od2,
  output logic ov3,
  output logic [7:0] od3,
  output logic ov4,
  output logic [7:0] od4);
  typedef struct packed { logic signed [0:0] x; logic [5:0] y; logic signed [0:0] z; } t0; t0 [1:0] p0; t0 o0; always_ff @(posedge clk) begin if (iv0) p0 <= {p0[0], t0'(in0)}; o0.x <= p0[1].x + p0[0].y; o0.y <= p0[cfg[0]].y >>> p0[0].x; o0.z <= p0[0].x > p0[1].z ? p0[1].z : -p0[0].y; end
  logic [2:0] mk1; wire [2:0] rq1x = in0[2:0]; wire [2:0] hi1 = rq1x & mk1; wire [2:0] pk1 = |hi1 ? hi1 : rq1x; logic [2:0] gt1; always_comb begin gt1 = '0; for (int j=2;j>=0;j--) if (pk1[j]) gt1 = 3'(1) << j; end always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk1 <= '1; else begin if (iv0 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  logic [3:0][7:0] m2;
  logic [1:0] wp2, rp2; logic [2:0] n2; wire full2 = n2 == 4; wire ne2 = n2 != 0; wire pu2 = iv0 & ~full2; wire po2 = en1 & ne2;
  always @(posedge clk) if (~rst_n) wp2 <= 0; else begin if (pu2) wp2 <= wp2 == 3 ? '0 : wp2 + 1'b1; end
  always @(posedge clk) if (~rst_n) rp2 <= 0; else begin if (po2) rp2 <= rp2 == 3 ? '0 : rp2 + 1'b1; end
  always @(posedge clk) if (~rst_n) n2 <= '0; else begin n2 <= n2 + pu2 - po2; end
  always @(posedge clk) if (pu2) m2[wp2] <= o0;
  wire [7:0] nmq2 = m2[rp2];
  assign ov0 = iv0; assign od0 = o0;
  assign ov1 = (|gt1); always_ff @(posedge clk) od1 <= gt1;
  assign ov2 = ne2; assign od2 = nmq2;
  assign ov3 = ne2; assign od3 = nmq2;
  assign ov4 = ne2; always_ff @(posedge clk) od4 <= nmq2;
endmodule
