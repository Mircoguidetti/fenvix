module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [23:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [3:0] od2,
  output logic ov3,
  output logic [3:0] od3,
  output logic ov4,
  output logic [23:0] od4,
  output logic ov5,
  output logic [3:0] od5);
  typedef struct packed { logic [3:0] x; logic signed [10:0] y; logic [8:0] z; } t0; t0 [1:0] p0; t0 o0; always_ff @(posedge clk) begin if (iv0) p0 <= {p0[0], t0'(in0)}; o0.x <= p0[1].x + p0[0].y; o0.y <= p0[cfg[0]].y ^ p0[0].x; o0.z <= p0[0].x > p0[1].z ? p0[1].z : -p0[0].y; end
  typedef struct packed { logic [1:0] x; logic [16:0] y; logic signed [4:0] z; } t1; t1 [1:0] p1; t1 o1; always_ff @(posedge clk) begin if (iv0) p1 <= {p1[0], t1'(o0)}; o1.x <= p1[1].x + p1[0].y; o1.y <= p1[cfg[0]].y ^ p1[0].x; o1.z <= p1[0].x > p1[1].z ? p1[1].z : -p1[0].y; end
  logic signed [7:0] a2 [4]; logic signed [7:0] b2 [4]; logic signed [11:0] ac2 [4]; logic signed [15:0] s2;
  for (genvar g=0;g<4;g++) begin : mac2 assign a2[g] = in0[(g*8) % 17 +: 8]; assign b2[g] = cfg[g%8 +: 8]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac2[g] <= '1; else begin if (iv0 & en0) ac2[g] <= cfg[15] ? '0 : ac2[g] - ($signed(a2[g]) * $signed({1'b0, b2[g]})); end end
  assign s2 = ac2[0] + ac2[1] + ac2[2] + ac2[3];
  logic [7:0] a3 [4]; logic signed [7:0] b3 [4]; logic [19:0] ac3 [4]; logic signed [23:0] s3;
  for (genvar g=0;g<4;g++) begin : mac3 assign a3[g] = o0[(g*8) % 17 +: 8]; assign b3[g] = cfg[g%8 +: 8]; always @(posedge clk) if (~rst_n) ac3[g] <= 0; else begin ac3[g] <= cfg[15] ? '0 : ac3[g] + ((a3[g] * b3[g]) >>> cfg[2:0]); end end
  assign s3 = ac3[0] + ac3[1] + ac3[2] + ac3[3];
  wire signed [23:0] x4 = o1; logic signed [3:0] y4; wire [2:0] sh4 = cfg[7:3];
  wire signed [23:0] z4 = (x4 + (sh4 == 0 ? 0 : (24'sd1 <<< (sh4 - 1)))) >>> sh4; assign y4 = (&z4[23:3] | ~|z4[23:3]) ? z4[3:0] : {z4[23], {3{~z4[23]}}};
  typedef struct packed { logic [3:0] x; logic [14:0] y; logic signed [4:0] z; } t6; t6 [1:0] p6; t6 o6; always_ff @(posedge clk) begin if ((|s3[1:0])) p6 <= {p6[0], t6'(s3)}; o6.x <= p6[1].x + p6[0].y; o6.y <= p6[cfg[0]].y >>> p6[0].x; o6.z <= p6[0].x > p6[1].z ? p6[1].z : -p6[0].y; end
  logic [2:0] lz7; logic [3:0] nn7; wire [3:0] nx7 = y4[3:0]; function automatic logic [2:0] fz7(input logic [3:0] x); fz7 = 4; for (int j=3;j>=0;j--) if (x[j]) return 3 - j; endfunction assign lz7 = fz7(nx7); assign nn7 = nx7 << lz7;
  assign ov0 = iv0; always_ff @(posedge clk) od0 <= o0;
  assign ov1 = iv0; assign od1 = s2;
  assign ov2 = iv0; assign od2 = y4;
  assign ov3 = iv0; assign od3 = y4;
  assign ov4 = (|s3[1:0]); assign od4 = o6;
  assign ov5 = iv0; assign od5 = nn7;
endmodule
