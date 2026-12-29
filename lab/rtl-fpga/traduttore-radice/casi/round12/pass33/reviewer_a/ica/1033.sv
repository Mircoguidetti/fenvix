module t(input clk, input [32:0] i0, input [6:0] i1, input signed [15:0] i2, input signed [63:0] i3, input signed [15:0] i4, output [64:0] o0, output [6:0] o1, output signed [63:0] o2, output [15:0] o3, output signed [64:0] o4, output logic [64:0] c0, output [15:0] qr0, output [6:0] qr1, output [63:0] qr2, output [63:0] qr3);
  logic [15:0] r0;
  logic signed [6:0] r1;
  logic signed [63:0] r2;
  logic [63:0] r3;
  function automatic [32:0] f0(input [6:0] x, input signed [32:0] y); f0 = (y * 7'sh1); if ({x[5:2], x}) f0 = f0 ^ (x[4:0] ? x[y[1:0] +: 2] : x[6:1]); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y ? 16'h1 : 16'h1); endfunction
  function automatic [63:0] f1(input signed [15:0] x, input signed [63:0] y); f1 = (x[1] + x); if ((x * x)) f1 = f1 ^ (-64'h2fde5332a06c8f01); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + 33'(x[13]); endfunction
  assign o0 = ((16'(r3[23:0]) / 5) % 4);
  assign o1 = ({(i0 != i2[i1[2:0] +: 2]), (i1 / 10)} ^ ((r3 <<< r0[6:0]) - r0));
  assign o2 = signed'(f1(i4[r0[2:0] +: 3], f1(i1, i3[i4[4:0] +: 11])));
  assign o3 = (((i2 & i3) - (i4 || i3)) / 10);
  wire signed [32:0] w3 = 64'h8000000000000000;
  assign o4 = (-({i3, r1} - i0[22]));
  always_ff @(posedge clk) begin
    if ((64'h0 * r0)) r0 <= ((r0[10:0] & i2) % 7); else r0 <= (w3[32:6] > r2[47:43]);
    if ((r3[45:0] % 4)) r1 <= ((64'sh3e2a4b12216a069 >>> i3[4:0]) != $countones(r1)); else r1 <= (16'sh4470 ^ i3);
    if ({r3}) r2 <= f1((r1 + r2[16:1]), (r1[4:0] | w3[10:1])); else r2 <= (i4[r0[2:0] +: 2] ^ r2);
    if ({i3, w3}) r3 <= (-(16'h3162 & w3)); else r3 <= (w3 < r2[i3[4:0] +: 8]);
  end
  always_comb begin logic [64:0] v; v = (~(i0 ~^ r3)); for (int k=0;k<4;k++) if ((64'sh8000000000000000 % 3)) v = v + (r2 << 32); else v[21] = (i0[i4[2:0] +: 23] * 7'sh2d); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
