module t(
  input logic clk,
  input logic ckb,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [31:0] in0,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [31:0] od0,
  output logic ov1,
  output logic [31:0] od1,
  output logic ov2,
  output logic [7:0] od2);
  logic [5:0] lz0; logic [31:0] nn0; wire [31:0] nx0 = in0[31:0]; always_comb begin lz0 = '0; for (int j=31;j>=0;j--) begin if (nx0[j]) break; lz0 = lz0 + 1; end end assign nn0 = nx0 << lz0;
  wire signed [31:0] x1 = nn0; logic signed [7:0] y1; wire [4:0] sh1 = cfg[7:3];
  function automatic logic signed [7:0] fs1(input logic signed [31:0] q); if (q > 32'sd127) return 127; if (q < -32'sd128) return -128; return q; endfunction wire signed [31:0] z1 = (x1 + (sh1 == 0 ? 0 : (32'sd1 <<< (sh1 - 1)))) >>> sh1; always_comb y1 = fs1(z1);
  logic [31:0] gq2; for (genvar g=0;g<2;g++) begin : cg2 logic l; wire gc; always @(*) if (~ckb) l = iv0 | te; assign gc = ckb & l; always_ff @(posedge gc) gq2[g*16 +: 16] <= nn0[g*16 +: 16] ; end
  wire signed [31:0] x3 = nn0; logic signed [7:0] y3; wire [4:0] sh3 = cfg[7:3];
  wire signed [31:0] z3 = (x3 >>> sh3) + $signed({1'b0, sh3 != 0 && x3[sh3 - 1]}); always_comb if (z3 > 127) y3 = 127; else if (z3 < -128) y3 = {1'b1, {7{1'b0}}}; else y3 = z3[7:0];
  assign ov0 = iv0; assign od0 = nn0;
  assign ov1 = iv0; always_ff @(posedge ckb) od1 <= gq2;
  assign ov2 = iv0; always_ff @(posedge ckb) od2 <= y3;
endmodule
