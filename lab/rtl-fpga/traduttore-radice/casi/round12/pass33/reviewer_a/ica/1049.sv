module t(input clk, input signed [3:0] i0, input [31:0] i1, input [31:0] i2, input signed [3:0] i3, input [3:0] i4, output [199:0] o0, output signed [3:0] o1, output [199:0] o2, output signed [31:0] o3, output [7:0] o4, output logic [199:0] c0, output [3:0] qr0, output [7:0] qr1, output [39:0] qr2, output [199:0] qr3);
  logic signed [3:0] r0;
  logic signed [7:0] r1;
  logic [39:0] r2;
  logic [199:0] r3;
  function automatic signed [199:0] f0(input [3:0] x, input [199:0] y); f0 = y[x[3:0] +: 1]; endfunction
  function automatic signed [31:0] f1(input [31:0] x, input [39:0] y); f1 = (y[y[4:0] +: 2] + x); if ($signed(y)) f1 = f1 ^ y; for (int k=0;k<3;k++) f1 = {f1, 1'b0} + x[y[3:0] +: 11]; endfunction
  assign o0 = {((i0 != i3[1:1]) ^ i2), {3{r3[86:0]}}, (-(i2[5:0] == i0))};
  assign o1 = ({(i3 ? i3[0:0] : i2[6:4]), (r3[42:34] != i4[3:1])} * {$signed(i2[30:0]), {i4[0:0], i3[2:0]}, (i4 ^ i4)});
  assign o2 = ((-(&(r0[i2[0:0] +: 2]))) < (i3 != (-r1)));
  assign o3 = (((i2 <<< i2[2:0]) << 3) >= ({4'h7, r2, r1[2:1]} ^ i2));
  wire [7:0] w3 = signed'((r3 + i0));
  assign o4 = ({8'(i2), (-i4)} / 3);
  wire signed [7:0] w4 = 40'((i2 ^ r3));
  always_ff @(posedge clk) begin
    r0 <= (((-i2) ~^ (r3 ~^ r2)) ~^ (|((-r1[4]))));
    if ((4'sh8 + i2)) r1 <= 200'({40'hffffffffff, i4, r0}); else r1 <= r1;
    r2 <= (w4 < r1); r2[r0[2:0] +: 30] <= {2{(r2 ~^ i2)}};
    r3 <= (-$unsigned((w4 + i2[1:0])));
  end
  always_comb begin logic [199:0] v; v = ((w3 & i4) >> 3); for (int k=0;k<4;k++) if ((40'h8000000000 / 4)) v = v + (i2 | w4[w3[1:0] +: 4]); else v[155] = (i4[0:0] <<< i1[3:0]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
