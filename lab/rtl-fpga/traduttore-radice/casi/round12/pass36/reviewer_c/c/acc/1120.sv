module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [63:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [63:0] od0,
  output logic ov1,
  output logic [27:0] od1,
  output logic ov2,
  output logic [63:0] od2);
  typedef struct packed { logic signed [10:0] x; logic [31:0] y; logic signed [20:0] z; } t0; t0 [1:0] p0; t0 o0; always_ff @(posedge clk) begin if (iv0) p0 <= {p0[0], t0'(in0)}; o0.x <= p0[1].x + p0[0].y; o0.y <= p0[cfg[0]].y + p0[0].x; o0.z <= p0[0].x > p0[1].z ? p0[1].z : -p0[0].y; end
  logic signed [7:0] a1 [4]; logic [7:0] b1 [4]; logic signed [23:0] ac1 [4]; logic signed [27:0] s1;
  for (genvar g=0;g<4;g++) begin : mac1 assign a1[g] = o0[(g*8) % 57 +: 8]; assign b1[g] = cfg[g%8 +: 8]; always @(posedge clk) if (~rst_n) ac1[g] <= 0; else begin ac1[g] <= cfg[15] ? '0 : ac1[g] + (cfg[4] ? a1[g] * b1[g] : a1[g] - b1[g]); end end
  always_comb begin s1 = '0; for (int j=0;j<4;j++) s1 += ac1[j]; end
  logic [3:0] a2 [2]; logic signed [3:0] b2 [2]; logic [47:0] ac2 [2]; logic signed [51:0] s2;
  for (genvar g=0;g<2;g++) begin : mac2 assign a2[g] = s1[(g*4) % 25 +: 4]; assign b2[g] = cfg[g%8 +: 4]; always @(posedge clk) if (~rst_n) ac2[g] <= 0; else begin if (iv0 & en1) ac2[g] <= cfg[15] ? '0 : ac2[g] - (cfg[4] ? a2[g] * b2[g] : a2[g] - b2[g]); end end
  assign s2 = ac2[0] + ac2[1];
  logic tg3; logic [2:0] sy3; logic [63:0] hd3, cq3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) tg3 <= 0; else begin if (iv0) tg3 <= ~tg3; end always @(posedge clk) if (iv0) hd3 <= o0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sy3 <= 0; else begin sy3 <= {sy3[1:0], tg3}; end always @(posedge clk) if (^sy3[2:1]) cq3 <= hd3;
  assign ov0 = iv0; assign od0 = o0;
  assign ov1 = iv0; assign od1 = s1;
  assign ov2 = (^sy3[2:1]); assign od2 = cq3;
endmodule
