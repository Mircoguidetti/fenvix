module t(input clk, input [94:0] i0, input [94:0] i1, input signed [63:0] i2, input [0:0] i3, input signed [129:0] i4, output [129:0] o0, output [30:0] o1, output signed [30:0] o2, output signed [0:0] o3, output [30:0] o4, output logic [127:0] c0, output [0:0] qr0, output [0:0] qr1, output [127:0] qr2, output [129:0] qr3);
  logic signed [0:0] r0;
  logic [0:0] r1;
  logic signed [127:0] r2;
  logic [129:0] r3;
  function automatic [30:0] f0(input signed [0:0] x, input [0:0] y); f0 = (x % 4); if ((y ^ x)) f0 = f0 ^ (x + 31'h1b70813b); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + x; endfunction
  function automatic signed [94:0] f1(input signed [30:0] x, input [0:0] y); f1 = (y >= x[2]); if ((~&(x))) f1 = f1 ^ (~x); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + y; endfunction
  assign o0 = (r2[127] == (i4 | (^(r0))));
  assign o1 = (r1 && {3{(~i3)}});
  wire signed [63:0] w1 = ((&(31'h40000000)) == (i3 + 31'sh4551f7f3));
  assign o2 = (r1 < r3);
  assign o3 = (|((i4 <= (~r3))));
  assign o4 = (f0((&(i2)), (i2 >= r3[88:0])) << 1);
  wire signed [129:0] w4 = ((~31'sh5c564a5d) ? (~r0) : (i4 ^ r2));
  always_ff @(posedge clk) begin
    if ((r2[93:28] % 7)) r0 <= ((i4[78:0] ^ 1'h1) < (^(r3))); else r0 <= (^(64'hffffffffffffffff));
    r1 <= f1({2{(-i0)}}, (!((i4 / 10))));
    r2 <= (r0 || i4[78]); r2[w4[5:0] +: 37] <= (~(i4 >= i2[61:41]));
    r3 <= {((i0[90:76] >>> r3[6:0]) ^ {64'h5b79efc4c43a5bd2, 31'h0, r2}), {4{i2[58:0]}}, {(w1 & i2[i4[4:0] +: 27]), (w1[17:5] ? w4 : i0)}};
  end
  always_comb begin logic [127:0] v; v = ((i4 - i0[18:0]) - {i3}); for (int k=0;k<4;k++) if ((64'h836c8b59583c1481 ? r1 : i3)) v = v + (v ? r3 : i3); else v[96] = 64'sh1; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
