//TOP t
// wires array: two processes write different lanes at moving places, blocking, read back, field of row
module t(input clk, input [1:0] s0, s1, input [31:0] a, b, input we0, we1, output logic [255:0] y0, y1, output logic [31:0] z);
  logic [255:0] m [2];
  logic [255:0] n [2];
  // comb: lanes from s
  always_comb begin
    n[0] = '0; n[1] = '1;
    n[0][{s0,5'd0} +: 32] = a;
    n[s1[0]][{s0,5'd0} +: 32] = n[0][{s1,5'd0} +: 32] ^ b;
    if (we0) n[1][{1'b1,s1,5'd0} +: 32] = n[1][{s0,5'd0} +: 32] + 1;
    n[we1][{s0, 5'd0} + 16 +: 32] = b;
  end
  always_ff @(posedge clk) begin
    if (we0) m[s0[0]][{1'b0,s0,5'd0} +: 32] <= a;
    if (we1) m[s0[1]][{1'b0,s1,5'd0} +: 32] <= b;
    if (we0 & we1) m[0][{s1,5'd0} +: 64] <= {a,b};
  end
  always_ff @(posedge clk) begin
    if (we1) m[s1[0]][{1'b1,s0,5'd0} +: 32] <= a ^ b;
  end
  assign y0 = m[0] ^ n[0]; assign y1 = m[1] ^ n[1]; assign z = m[s0[0]][{s1,5'd0} +: 32];
endmodule
