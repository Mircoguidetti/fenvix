module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [7:0] in0,
  input logic iv1,
  input logic [39:0] in1,
  input logic iv2,
  input logic [39:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [23:0] od1,
  output logic ov2,
  output logic [23:0] od2,
  output logic ov3,
  output logic [23:0] od3);
  logic [3:0] a0 [3]; logic signed [3:0] b0 [3]; logic [19:0] ac0 [3]; logic signed [23:0] s0;
  for (genvar g=0;g<3;g++) begin : mac0 assign a0[g] = in1[(g*4) % 37 +: 4]; assign b0[g] = cfg[g%8 +: 4]; always @(posedge clk) begin ac0[g] <= cfg[15] ? '0 : ac0[g] + (a0[g] * b0[g]); if (!rst_n) ac0[g] <= 0; end end
  always @* begin : acc0 integer j; s0 = ac0[0]; for (j=1;j<3;j=j+1) s0 = s0 + $signed(ac0[j]); end
  logic [4:0] lz1; logic [23:0] nn1; wire [23:0] nx1 = s0[23:0]; function automatic logic [4:0] fz1(input logic [23:0] x); fz1 = 24; for (int j=23;j>=0;j--) if (x[j]) return 23 - j; endfunction assign lz1 = fz1(nx1); assign nn1 = nx1 << lz1 >> cfg[1:0];
  logic [2:0] pv2; logic [23:0] pd2 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv2 <= 0; else begin if (en0) pv2 <= {pv2[1:0], iv1}; end always @(posedge clk) if (en0) begin pd2[0] <= nn1; for (int j=1;j<3;j++) pd2[j] <= pd2[j-1]; end
  wire [23:0] nmq2 = pd2[2];
  typedef struct packed { logic signed [2:0] x; logic signed [19:0] y; logic [0:0] z; } t3; t3 [1:0] p3; t3 o3; always_ff @(posedge clk) begin if (iv1) p3 <= {p3[0], t3'(s0)}; o3.x <= p3[1].x + p3[0].y; o3.y <= p3[cfg[0]].y * p3[0].x; o3.z <= p3[0].x > p3[1].z ? p3[1].z : -p3[0].y; end
  logic [2:0] pv4; logic [23:0] pd4 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv4 <= 0; else begin if (en1) pv4 <= {pv4[1:0], iv1}; end always @(posedge clk) if (en1) begin pd4[0] <= o3; for (int j=1;j<3;j++) pd4[j] <= pd4[j-1]; end
  wire [23:0] nmq4 = pd4[2];
  assign ov0 = iv1; assign od0 = s0;
  assign ov1 = iv1; always_ff @(posedge clk) od1 <= nn1;
  assign ov2 = pv2[2]; always_ff @(posedge clk) od2 <= nmq2;
  assign ov3 = pv4[2]; assign od3 = nmq4;
endmodule
