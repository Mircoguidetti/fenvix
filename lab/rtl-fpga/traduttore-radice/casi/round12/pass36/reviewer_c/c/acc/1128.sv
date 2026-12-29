module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [39:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [23:0] od1,
  output logic ov2,
  output logic [23:0] od2);
  logic [4:0] lz0; logic [23:0] nn0; wire [23:0] nx0 = in0[23:0]; function automatic logic [4:0] fz0(input logic [23:0] x); fz0 = 24; for (int j=23;j>=0;j--) if (x[j]) return 23 - j; endfunction assign lz0 = fz0(nx0); assign nn0 = {nx0, nx0} >> (24 - lz0);
  logic [39:0] gq1; for (genvar g=0;g<4;g++) begin : cg1 logic l; wire gc; always_latch if (!clk) l = iv0 | te; assign gc = clk & l; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq1[g*10 +: 10] <= g; else gq1[g*10 +: 10] <= in0[g*10 +: 10] ^ gq1[g*10 +: 10]; end
  logic [4:0] lz2; logic [23:0] nn2; wire [23:0] nx2 = in0[23:0]; always_comb begin lz2 = '0; for (int j=23;j>=0;j--) begin if (nx2[j]) break; lz2 = lz2 + 1; end end assign nn2 = nx2 << lz2;
  assign ov0 = iv0; assign od0 = nn0;
  assign ov1 = iv0; assign od1 = nn2;
  assign ov2 = iv0; always_ff @(posedge clk) od2 <= nn2;
endmodule
