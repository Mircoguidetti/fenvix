module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [23:0] in0,
  input logic iv1,
  input logic [7:0] in1,
  input logic iv2,
  input logic signed [23:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [7:0] od0,
  output logic ov1,
  output logic [23:0] od1,
  output logic ov2,
  output logic [51:0] od2);
  logic [1:0] pv0; logic [1:0][7:0] pd0; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv0 <= 0; end else pv0 <= pv0 << 1 | iv1; end always @(posedge clk) pd0 <= {pd0[0:0], 8'(in1)};
  wire [7:0] nmq0 = pd0[1];
  typedef struct packed { logic signed [3:0] x; logic signed [10:0] y; logic signed [8:0] z; } t1; t1 [1:0] p1; t1 o1; always_ff @(posedge clk) begin if (iv2) p1 <= {p1[0], t1'(in2)}; o1.x <= p1[1].x + p1[0].y; o1.y <= p1[cfg[0]].y * p1[0].x; o1.z <= p1[0].x > p1[1].z ? p1[1].z : -p1[0].y; end
  logic [3:0] a2 [3]; logic signed [3:0] b2 [3]; logic [47:0] ac2 [3]; logic signed [51:0] s2;
  for (genvar g=0;g<3;g++) begin : mac2 assign a2[g] = o1[(g*4) % 21 +: 4]; assign b2[g] = cfg[g%8 +: 4]; always @(posedge clk) begin if (iv2 & en1) ac2[g] <= cfg[15] ? '0 : ac2[g] + ((a2[g] * b2[g]) >>> cfg[2:0]); if (!rst_n) ac2[g] <= '0; end end
  always_comb begin s2 = '0; for (int j=0;j<3;j++) s2 += ac2[j]; end
  assign ov0 = pv0[1]; always_ff @(posedge clk) od0 <= nmq0;
  assign ov1 = iv2; assign od1 = o1;
  assign ov2 = iv2; assign od2 = s2;
endmodule
