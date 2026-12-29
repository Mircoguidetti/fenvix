module t(input clk, input [64:0] i0, input signed [63:0] i1, input signed [32:0] i2, input [6:0] i3, input [63:0] i4, output [32:0] o0, output signed [6:0] o1, output [15:0] o2, output signed [6:0] o3, output signed [63:0] o4, output logic [32:0] c0, output [6:0] qr0, output [63:0] qr1, output [6:0] qr2, output [32:0] qr3);
  logic [6:0] r0;
  logic [63:0] r1;
  logic [6:0] r2;
  logic signed [32:0] r3;
  function automatic signed [32:0] f0(input [6:0] x, input signed [64:0] y); f0 = (y + y[10:0]); if ((-x)) f0 = f0 ^ {3{x}}; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y[9] ~^ y); endfunction
  function automatic [64:0] f1(input signed [63:0] x, input signed [64:0] y); f1 = (64'hffffffffffffffff << 32); if ((y || x)) f1 = f1 ^ (x[51] || y); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (16'h8000 ~^ y); endfunction
  assign o0 = (i3 | (^($unsigned(r1[i2[4:0] +: 9]))));
  wire [15:0] w0 = $unsigned((i3[r0[1:0] +: 1] || i2));
  assign o1 = (~&(($countones(i2[27:0]) ^ (i1 < r3))));
  wire [32:0] w1 = $unsigned((64'had765f769ea60379 >= r3));
  assign o2 = (($countones(r0[2:0]) ? (i3 + i2[13:0]) : (-w0[6:1])) <<< i1[6:0]);
  assign o3 = f0(i3, {16'he05f, (i0 - i1), (w0 / 4)});
  assign o4 = i1[i0[3:0] +: 38];
  always_ff @(posedge clk) begin
    r0 <= (r1[8] && i3); r0[r3[1:0] +: 1] <= $signed(f0(i1, r2));
    if ({i1, i2[i1[2:0] +: 20]}) r1 <= ((w1 ? r3 : 33'h171312100) > (~r1[35:0])); else r1 <= (16'h0 & i0);
    r2 <= $countones(w1);
    r3 <= $countones(w1); r3[w1[2:0] +: 26] <= ((64'sh0 <= w0[r2[2:0] +: 9]) != (r0 == i0));
  end
  always_comb begin logic [32:0] v; v = ((r3 / 10) || (r0[5:2] + r1)); for (int k=0;k<4;k++) if ((w1 == i0)) v = v + f1(r0[2:0], w1[21:0]); else v[23] = (r0[0:0] ~^ r3); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
