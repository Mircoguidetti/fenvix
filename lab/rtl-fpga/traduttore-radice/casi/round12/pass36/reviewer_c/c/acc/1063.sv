module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [71:0] in0,
  input logic iv1,
  input logic signed [127:0] in1,
  input logic iv2,
  input logic signed [31:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [27:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [7:0] od2,
  output logic ov3,
  output logic [7:0] od3);
  logic [3:0] a0 [2]; logic [3:0] b0 [2]; logic [23:0] ac0 [2]; logic signed [27:0] s0;
  for (genvar g=0;g<2;g++) begin : mac0 assign a0[g] = in2[(g*4) % 29 +: 4]; assign b0[g] = cfg[g%8 +: 4]; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin ac0[g] <= 0; end else if (iv2) ac0[g] <= cfg[15] ? '0 : ac0[g] + ($signed(a0[g]) * $signed({1'b0, b0[g]})); end end
  assign s0 = ac0[0] + ac0[1];
  logic [4:0] lz1; logic [15:0] nn1; wire [15:0] nx1 = in1[15:0]; always_comb begin lz1 = '0; for (int j=15;j>=0;j--) begin if (nx1[j]) break; lz1 = lz1 + 1; end end assign nn1 = nx1 << lz1 >> cfg[1:0];
  logic [3:0] lz2; logic [7:0] nn2; wire [7:0] nx2 = nn1[7:0]; function automatic logic [3:0] fz2(input logic [7:0] x); fz2 = 8; for (int j=7;j>=0;j--) if (x[j]) return 7 - j; endfunction assign lz2 = fz2(nx2); assign nn2 = nx2 << lz2;
  assign ov0 = iv2; always_ff @(posedge clk) od0 <= s0;
  assign ov1 = iv1; assign od1 = nn1;
  assign ov2 = iv1; assign od2 = nn2;
  assign ov3 = iv1; assign od3 = nn2;
endmodule
