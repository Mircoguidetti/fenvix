module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [15:0] in0,
  input logic iv1,
  input logic [39:0] in1,
  input logic iv2,
  input logic signed [15:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [39:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [2:0] od2);
  typedef struct packed { logic signed [7:0] x; logic [17:0] y; logic [13:0] z; } t0; t0 [1:0] p0; t0 o0; always_ff @(posedge clk) begin if (iv1) p0 <= {p0[0], t0'(in1)}; o0.x <= p0[1].x + p0[0].y; o0.y <= p0[cfg[0]].y ^ p0[0].x; o0.z <= p0[0].x > p0[1].z ? p0[1].z : -p0[0].y; end
  logic [3:0][15:0] m1;
  logic [1:0] wp1, rp1; logic [2:0] n1; wire full1 = n1 == 4; wire ne1 = n1 != 0; wire pu1 = iv2 & ~full1; wire po1 = en0 & ne1;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp1 <= 0; else begin if (pu1) wp1 <= wp1 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp1 <= 0; else begin if (po1) rp1 <= rp1 == 3 ? '0 : rp1 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n1 <= '0; else begin n1 <= pu1 == po1 ? n1 : pu1 ? n1 + 1'b1 : n1 - 1'b1; end
  always @(posedge clk) if (pu1) m1[wp1] <= in2;
  wire [15:0] nmq1 = m1[rp1];
  logic [2:0] mk2; wire [2:0] rq2x = in2[2:0]; wire [2:0] hi2 = rq2x & mk2; wire [2:0] pk2 = |hi2 ? hi2 : rq2x; logic [2:0] gt2; always_comb begin gt2 = '0; for (int j=2;j>=0;j--) if (pk2[j]) gt2 = 3'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk2 <= '1; end else if (iv2 & |gt2) mk2 <= ~(gt2 | (gt2 - 1)); end
  assign ov0 = iv1; assign od0 = o0;
  assign ov1 = ne1; always_ff @(posedge clk) od1 <= nmq1;
  assign ov2 = (|gt2); assign od2 = gt2;
endmodule
