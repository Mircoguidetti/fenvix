module t(input clk, input signed [63:0] i0, input [0:0] i1, input signed [63:0] i2, input [0:0] i3, input signed [30:0] i4, output [129:0] o0, output signed [129:0] o1, output signed [0:0] o2, output [30:0] o3, output [0:0] o4, output logic [63:0] c0, output [0:0] qr0, output [129:0] qr1, output [94:0] qr2, output [30:0] qr3);
  logic [0:0] r0;
  logic signed [129:0] r1;
  logic [94:0] r2;
  logic signed [30:0] r3;
  function automatic [94:0] f0(input signed [0:0] x, input [0:0] y); f0 = (y * y); if ({y}) f0 = f0 ^ (x | x); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y << y); endfunction
  function automatic signed [94:0] f1(input [129:0] x, input signed [63:0] y); f1 = ((x && x) >= (~^(y[53:22]))); endfunction
  assign o0 = {r1, (~(r3[3] - i2)), $countones($signed(i4))};
  assign o1 = r1;
  wire signed [30:0] w1 = ({64'sh0, 64'h1, r2} | (-r2));
  assign o2 = (((-i4) ^ $countones(r3[8:5])) << r3[2:0]);
  wire [63:0] w2 = (|(128'(r0)));
  assign o3 = (((31'h2bda30d6 ~^ 64'h1) << i1) != ((-r2[i2[5:0] +: 3]) + i2[r1[4:0] +: 2]));
  assign o4 = (128'(w1) % 4);
  always_ff @(posedge clk) begin
    r0 <= (r3 == r3); r0[0 +: 1] <= ((~i2[33:0]) & (i4 <= i1));
    r1 <= ((r1[19] | (i2[57] ~^ 64'sh22fc6915e0299d4)) < (~64'(i3)));
    if ((~i0[19:0])) r2 <= {(64'sh8000000000000000 ~^ i3), (r1[r2[5:0] +: 23] - i0)}; else r2 <= (w1 ? 64'sh1 : w2[6:0]);
    r3 <= {2{(~^((i4 > r1)))}};
  end
  always_comb begin logic [63:0] v; v = ($countones(r1) << 31); for (int k=0;k<2;k++) if ((r2 > i3)) v = v + (w1 && i4[23:9]); else v[51] = {3{1'h1}}; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
