module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [31:0] in0,
  input logic iv1,
  input logic signed [8:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [8:0] od0,
  output logic ov1,
  output logic [8:0] od1,
  output logic ov2,
  output logic [8:0] od2,
  output logic ov3,
  output logic [15:0] od3,
  output logic ov4,
  output logic [15:0] od4,
  output logic ov5,
  output logic [36:0] od5);
  logic [2:0] pv1; logic [2:0][8:0] pd1; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin pv1 <= 0; end else pv1 <= pv1 << 1 | iv1; end always @(posedge clk) pd1 <= {pd1[1:0], 9'(in1)};
  wire [8:0] nmq1 = pd1[2];
  (* ram_style = "block" *) logic [8:0] sm2 [8]; logic [2:0] wa2, ra2; logic [8:0] rq2, r22;
  always @(posedge clk) if (~rst_n) wa2 <= 0; else begin if (pv1[2]) wa2 <= wa2 + 1; end
  assign ra2 = cfg[5:3];
  always @(posedge clk) if (pv1[2]) sm2[wa2] <= nmq1; always @(posedge clk) if (en1) rq2 <= sm2[ra2];
  always @(posedge clk) r22 <= rq2;
  typedef struct packed { logic [3:0] x; logic [3:0] y; logic signed [0:0] z; } t3; t3 [1:0] p3; t3 o3; always_ff @(posedge clk) begin if (^rq2) p3 <= {p3[0], t3'(rq2)}; o3.x <= p3[1].x + p3[0].y; o3.y <= p3[cfg[0]].y >>> p3[0].x; o3.z <= p3[0].x > p3[1].z ? p3[1].z : -p3[0].y; end
  logic [3:0] a4 [2]; logic [3:0] b4 [2]; logic [11:0] ac4 [2]; logic signed [15:0] s4;
  for (genvar g=0;g<2;g++) begin : mac4 assign a4[g] = o3[(g*4) % 6 +: 4]; assign b4[g] = cfg[g%8 +: 4]; always @(posedge clk) begin if (^rq2 & en2) ac4[g] <= cfg[15] ? '0 : ac4[g] + ($signed(a4[g]) * $signed({1'b0, b4[g]})); if (!rst_n) ac4[g] <= '0; end end
  always_comb begin s4 = '0; for (int j=0;j<2;j++) s4 += ac4[j]; end
  logic [4:0] a5 [8]; logic [4:0] b5 [8]; logic [32:0] ac5 [8]; logic signed [36:0] s5;
  for (genvar g=0;g<8;g++) begin : mac5 assign a5[g] = rq2[(g*5) % 5 +: 5]; assign b5[g] = cfg[g%8 +: 5]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac5[g] <= '0; end else if (^rq2) ac5[g] <= cfg[15] ? '0 : ac5[g] + (33'(a5[g]) * b5[g]); end end
  assign s5 = ac5[0] + ac5[1] + ac5[2] + ac5[3] + ac5[4] + ac5[5] + ac5[6] + ac5[7];
  typedef struct packed { logic [1:0] x; logic [7:0] y; logic [5:0] z; } t6; t6 [1:0] p6; t6 o6; always_ff @(posedge clk) begin if (^rq2) p6 <= {p6[0], t6'(s4)}; o6.x <= p6[1].x + p6[0].y; o6.y <= p6[cfg[0]].y >>> p6[0].x; o6.z <= p6[0].x > p6[1].z ? p6[1].z : -p6[0].y; end
  logic [36:0] m7 [4];
  logic [1:0] wp7, rp7; logic [2:0] n7; wire full7 = n7 == 4; wire ne7 = n7 != 0; wire pu7 = (|s5[1:0]) & ~full7; wire po7 = en2 & ne7;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp7 <= 0; else begin if (pu7) wp7 <= wp7 == 3 ? '0 : wp7 + 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rp7 <= 0; else begin if (po7) rp7 <= rp7 + 1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) n7 <= '0; else begin n7 <= n7 + pu7 - po7; end
  always @(posedge clk) if (pu7) m7[wp7] <= s5;
  wire [36:0] nmq7 = m7[rp7];
  assign ov0 = iv1; assign od0 = in1;
  assign ov1 = pv1[2]; always_ff @(posedge clk) od1 <= nmq1;
  assign ov2 = ^rq2; assign od2 = rq2;
  assign ov3 = ^rq2; assign od3 = s4;
  assign ov4 = ^rq2; assign od4 = o6;
  assign ov5 = ne7; assign od5 = nmq7;
endmodule
