module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [15:0] in0,
  input logic iv1,
  input logic signed [127:0] in1,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [6:0] od0,
  output logic ov1,
  output logic [15:0] od1,
  output logic ov2,
  output logic [2:0] od2);
  wire signed [127:0] x0 = in1; logic signed [6:0] y0; wire [3:0] sh0 = cfg[7:3];
  wire signed [127:0] z0 = (x0 >>> sh0) + $signed({1'b0, sh0 != 0 && x0[sh0 - 1]}); assign y0 = (&z0[127:6] | ~|z0[127:6]) ? z0[6:0] : {z0[127], {6{~z0[127]}}};
  logic [4:0] a1 [2]; logic signed [4:0] b1 [2]; logic [11:0] ac1 [2]; logic signed [15:0] s1;
  for (genvar g=0;g<2;g++) begin : mac1 assign a1[g] = y0[(g*5) % 3 +: 5]; assign b1[g] = cfg[g%8 +: 5]; always @(posedge clk) if (~rst_n) ac1[g] <= 0; else begin if (iv1) ac1[g] <= cfg[15] ? '0 : ac1[g] + ($signed(a1[g]) * $signed({1'b0, b1[g]})); end end
  assign s1 = ac1[0] + ac1[1];
  logic [2:0] mk2; wire [2:0] rq2x = in1[2:0]; wire [2:0] hi2 = rq2x & mk2; wire [2:0] pk2 = |hi2 ? hi2 : rq2x; logic [2:0] gt2; assign gt2 = pk2 & -pk2; always_ff @(posedge clk, negedge rst_n) begin if (rst_n == 1'b0) begin mk2 <= '1; end else if (iv1 & |gt2) mk2 <= ~(gt2 | (gt2 - 1)); end
  assign ov0 = iv1; assign od0 = y0;
  assign ov1 = iv1; assign od1 = s1;
  assign ov2 = (|gt2); assign od2 = gt2;
endmodule
