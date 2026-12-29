module t(input clk, input signed [3:0] i0, input [3:0] i1, input [199:0] i2, input signed [39:0] i3, input signed [7:0] i4, output [7:0] o0, output signed [39:0] o1, output signed [7:0] o2, output [3:0] o3, output signed [39:0] o4, output logic [39:0] c0, output [39:0] qr0, output [31:0] qr1, output [39:0] qr2, output [39:0] qr3);
  logic [39:0] r0;
  logic signed [31:0] r1;
  logic signed [39:0] r2;
  logic signed [39:0] r3;
  function automatic signed [199:0] f0(input [39:0] x, input signed [7:0] y); f0 = ((x[18:2] * x) >>> y[2:0]); endfunction
  function automatic signed [199:0] f1(input signed [31:0] x, input signed [7:0] y); f1 = ((^(y)) + x[1]); endfunction
  assign o0 = {$countones((i3 != i4)), {$unsigned(i1)}};
  assign o1 = ((i1[1:0] - (i1 << i2[3:0])) ~^ $unsigned((i3[39:1] - r3)));
  wire [7:0] w1 = ((i0 | i0) >= $countones(i3[r0[3:0] +: 14]));
  assign o2 = w1;
  assign o3 = ((f1(i3, r0[r1[2:0] +: 32]) && {i4[4:0], i2, i4}) & (-(40'h81b31802e2 * i3)));
  assign o4 = signed'(r3);
  wire [39:0] w4 = ((r2 & i3[4:4]) == (8'hfa | i4[i2[1:0] +: 4]));
  always_ff @(posedge clk) begin
    r0 <= (((r0[8:6] ? r2 : r0) + (w4[i0[2:0] +: 32] >>> r2[2:0])) != ((-w4) == (r0 && r0[2:0])));
    r1 <= {1{i0}}; r1[r3[0:0] +: 30] <= ($unsigned(r0[r2[3:0] +: 11]) ^ i3[11]);
    r2 <= (i4 ? r1 : w4); r2[r3[3:0] +: 15] <= f1((-i3), {w1, r1[6:6], i3});
    if ((w1[4] * i4)) r3 <= (f0(r3[i0[3:0] +: 2], r2) + (40'h0 <<< r3[4:0])); else r3 <= (r0[29:16] >> 7);
  end
  always_comb begin logic [39:0] v; v = f0($countones(8'h17), (r1 ~^ i4[2])); for (int k=0;k<2;k++) if ((w4 != i4)) v = v + (w4 | w4[29:0]); else v[2] = i0; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
