module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [39:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [39:0] od0,
  output logic ov1,
  output logic [39:0] od1,
  output logic ov2,
  output logic [15:0] od2,
  output logic ov3,
  output logic [15:0] od3);
  logic [2:0] pv0; logic [39:0] pd0 [3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pv0 <= 0; else begin pv0 <= {pv0[1:0], iv0}; end always @(posedge clk) begin pd0[0] <= in0; for (int j=1;j<3;j++) pd0[j] <= pd0[j-1]; end
  wire [39:0] nmq0 = pd0[2];
  logic [4:0] lz1; logic [27:0] nn1; wire [27:0] nx1 = in0[27:0]; always_comb begin lz1 = 28; for (int j=0;j<28;j++) if (nx1[j]) lz1 = 27-j; end assign nn1 = nx1 << lz1 >> cfg[1:0];
  logic [4:0] lz2; logic [27:0] nn2; wire [27:0] nx2 = in0[27:0]; function automatic logic [4:0] fz2(input logic [27:0] x); fz2 = 28; for (int j=27;j>=0;j--) if (x[j]) return 27 - j; endfunction assign lz2 = fz2(nx2); assign nn2 = nx2 << lz2 >> cfg[1:0];
  typedef struct packed { logic signed [12:0] x; logic [17:0] y; logic [8:0] z; } t3; t3 [1:0] p3; t3 o3; always_ff @(posedge clk) begin if (pv0[2]) p3 <= {p3[0], t3'(nmq0)}; o3.x <= p3[1].x + p3[0].y; o3.y <= p3[cfg[0]].y + p3[0].x; o3.z <= p3[0].x > p3[1].z ? p3[1].z : -p3[0].y; end
  logic signed [7:0] a4 [4]; logic signed [7:0] b4 [4]; logic signed [11:0] ac4 [4]; logic signed [15:0] s4;
  for (genvar g=0;g<4;g++) begin : mac4 assign a4[g] = nn1[(g*8) % 21 +: 8]; assign b4[g] = cfg[g%8 +: 8]; always @(posedge clk) if (~rst_n) ac4[g] <= 0; else begin ac4[g] <= cfg[15] ? '0 : ac4[g] + ($signed(a4[g]) * $signed({1'b0, b4[g]})); end end
  always @* begin : acc4 integer j; s4 = ac4[0]; for (j=1;j<4;j=j+1) s4 = s4 + $signed(ac4[j]); end
  assign ov0 = pv0[2]; always_ff @(posedge clk) od0 <= nmq0;
  assign ov1 = pv0[2]; assign od1 = o3;
  assign ov2 = iv0; always_ff @(posedge clk) od2 <= s4;
  assign ov3 = iv0; assign od3 = s4;
endmodule
