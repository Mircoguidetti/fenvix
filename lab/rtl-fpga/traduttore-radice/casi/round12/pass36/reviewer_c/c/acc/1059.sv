module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic [7:0] in0,
  input logic iv1,
  input logic [39:0] in1,
  input logic iv2,
  input logic [3:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [23:0] od0,
  output logic ov1,
  output logic [4:0] od1,
  output logic ov2,
  output logic [15:0] od2);
  logic [4:0] lz0; logic [23:0] nn0; wire [23:0] nx0 = in1[23:0]; always_comb begin lz0 = 24; for (int j=0;j<24;j++) if (nx0[j]) lz0 = 23-j; end assign nn0 = nx0 << lz0;
  logic [4:0] mk1; wire [4:0] rq1x = nn0[4:0]; wire [4:0] hi1 = rq1x & mk1; wire [4:0] pk1 = |hi1 ? hi1 : rq1x; logic [4:0] gt1; always_comb begin gt1 = '0; for (int j=4;j>=0;j--) if (pk1[j]) gt1 = 5'(1) << j; end always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk1 <= '1; end else if (iv1 & |gt1) mk1 <= ~(gt1 | (gt1 - 1)); end
  logic [4:0] lz3; logic [15:0] nn3; wire [15:0] nx3 = nn0[15:0]; function automatic logic [4:0] fz3(input logic [15:0] x); fz3 = 16; for (int j=15;j>=0;j--) if (x[j]) return 15 - j; endfunction assign lz3 = fz3(nx3); assign nn3 = nx3 << lz3;
  assign ov0 = iv1; assign od0 = nn0;
  assign ov1 = (|gt1); assign od1 = gt1;
  assign ov2 = iv1; always_ff @(posedge clk) od2 <= nn3;
endmodule
