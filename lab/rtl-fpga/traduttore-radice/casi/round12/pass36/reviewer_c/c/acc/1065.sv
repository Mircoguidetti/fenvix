module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [31:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [31:0] od0,
  output logic ov1,
  output logic [31:0] od1,
  output logic ov2,
  output logic [31:0] od2,
  output logic ov3,
  output logic [3:0] od3);
  typedef struct packed { logic signed [5:0] x; logic signed [15:0] y; logic [9:0] z; } t0; t0 [1:0] p0; t0 o0; always_ff @(posedge clk) begin if (iv0) p0 <= {p0[0], t0'(in0)}; o0.x <= p0[1].x + p0[0].y; o0.y <= p0[cfg[0]].y ^ p0[0].x; o0.z <= p0[0].x > p0[1].z ? p0[1].z : -p0[0].y; end
  logic [3:0][31:0] m1;
  logic [1:0] wp1, rp1; logic [2:0] n1; wire full1 = n1 == 4; wire ne1 = n1 != 0; wire pu1 = iv0 & ~full1; wire po1 = en2 & ne1;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp1 <= 0; else begin if (pu1) wp1 <= wp1 == 3 ? '0 : wp1 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp1 <= 0; else begin if (po1) rp1 <= rp1 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n1 <= '0; else begin n1 <= pu1 == po1 ? n1 : pu1 ? n1 + 1'b1 : n1 - 1'b1; end
  always @(posedge clk) if (pu1) m1[wp1] <= in0;
  wire [31:0] nmq1 = m1[rp1];
  logic [31:0] gq2; for (genvar g=0;g<2;g++) begin : cg2 logic l; wire gc; always_latch begin if (clk == 1'b0) l <= iv0 & cfg[g];  end assign gc = clk & l; always_ff @(posedge gc) gq2[g*16 +: 16] <= o0[g*16 +: 16] ^ gq2[g*16 +: 16]; end
  wire signed [31:0] x3 = o0; logic signed [3:0] y3; wire [3:0] sh3 = cfg[7:3];
  wire signed [31:0] z3 = (x3 + (sh3 == 0 ? 0 : (32'sd1 <<< (sh3 - 1)))) >>> sh3; always_comb if (z3 > 7) y3 = 7; else if (z3 < -8) y3 = {1'b1, {3{1'b0}}}; else y3 = z3[3:0];
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= o0;
  assign ov1 = ne1; assign od1 = nmq1;
  assign ov2 = iv0; assign od2 = gq2;
  assign ov3 = iv0; assign od3 = y3;
endmodule
