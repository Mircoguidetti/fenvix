module t(input clk, input signed [31:0] i0, input [7:0] i1, input signed [2:0] i2, input [0:0] i3, input signed [31:0] i4, output signed [0:0] o0, output signed [0:0] o1, output [2:0] o2, output signed [2:0] o3, output [12:0] o4, output logic [0:0] c0, output [31:0] qr0, output [31:0] qr1, output [12:0] qr2, output [2:0] qr3);
  logic signed [31:0] r0;
  logic signed [31:0] r1;
  logic [12:0] r2;
  logic [2:0] r3;
  function automatic [12:0] f0(input signed [0:0] x, input [0:0] y); f0 = ({x} + (&(y))); endfunction
  function automatic [12:0] f1(input [7:0] x, input signed [12:0] y); f1 = (-(~|(x))); endfunction
  assign o0 = {1{((r1 ? r3[0:0] : r0) - (r2 | i3))}};
  assign o1 = (((~r2) & (~i2[r2[0:0] +: 1])) <<< r2[4:0]);
  wire signed [12:0] w1 = (signed'(r2[1:0]) ~^ $unsigned(r2));
  assign o2 = f1(((i4 + i1) >> 3), (&(r0)));
  wire [7:0] w2 = f1(1'h1, (i4 * 8'she9));
  assign o3 = ((13'h17b0 || i1) != $unsigned((i3 <= i0)));
  wire signed [31:0] w3 = ((~i3) <= (w2[4:0] * w1));
  assign o4 = ($countones((i1[w2[0:0] +: 7] == 3'sh2)) - (i4 | {2{r1[11]}}));
  wire signed [7:0] w4 = (13'h1 ~^ (w3[r1[2:0] +: 24] ~^ w3));
  always_ff @(posedge clk) begin
    if ((r0[28:0] != w2[6:0])) r0 <= ({4{w2}} * (w4 % 4)); else r0 <= (-w3);
    r1 <= (i3 ~^ i4[12:0]); r1[w4[3:0] +: 9] <= ((i0[30:0] - i4) >> 1);
    r2 <= {4{r3[w1[0:0] +: 2]}}; r2[r3[2:0] +: 2] <= ((w4 ~^ r0[29]) ? w3[2] : i1);
    r3 <= f1(((-w1) + (w1 || w1)), (!((3'sh2 != w4))));
  end
  always_comb begin logic [0:0] v; v = ((-i0) > {2{w4}}); for (int k=0;k<4;k++) if ((r0 > i0)) v = v + (i0 && 13'sh1); else v[0] = (i1 ^ i0[9:4]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
