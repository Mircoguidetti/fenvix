module t(input clk, input signed [129:0] i0, input [127:0] i1, input signed [0:0] i2, input [30:0] i3, input signed [94:0] i4, output signed [0:0] o0, output signed [63:0] o1, output [63:0] o2, output signed [30:0] o3, output signed [63:0] o4, output logic [127:0] c0, output [30:0] qr0, output [0:0] qr1, output [94:0] qr2, output [30:0] qr3);
  logic [30:0] r0;
  logic [0:0] r1;
  logic signed [94:0] r2;
  logic [30:0] r3;
  function automatic [63:0] f0(input signed [94:0] x, input signed [30:0] y); f0 = (64'shffffffffffffffff | y); if ((x[68:21] * x[37:0])) f0 = f0 ^ (y && 1'h1); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + $signed(y[17]); endfunction
  function automatic signed [127:0] f1(input [94:0] x, input signed [0:0] y); f1 = ((y > x) < (64'shb31b6664f11fba63 * x)); endfunction
  assign o0 = $unsigned(({1'h1, i1[r1 +: 4]} + (~64'h1)));
  wire [63:0] w0 = ({i4[r2[5:0] +: 4], i1[47], r0} || (~r2[20]));
  assign o1 = (&((~&((i0 | r3)))));
  wire signed [127:0] w1 = f0((64'shffffffffffffffff || r3), $signed(64'h5992b1f011dde647));
  assign o2 = ((~(~r2)) ~^ ((i0 != i2) + {r3, i3[29:8], 64'shffffffffffffffff}));
  wire signed [63:0] w2 = ((w0 >>> w1[4:0]) || (^(i4[78:67])));
  assign o3 = (($signed(w2[22:18]) / 7) <= ((r1 - w0) >= signed'(w1)));
  assign o4 = {(&(r0)), f1(130'(i3), (r2 / 7)), ({1'sh1, i2, r3[2]} ~^ (^(r1)))};
  wire [94:0] w4 = {1{(i0 ~^ i1[w1[5:0] +: 37])}};
  always_ff @(posedge clk) begin
    case (i2) 0: r0 <= 130'((1'sh0 & r2)); 1, 2: r0 <= ($signed(w1[7]) & 95'(w2)); 3'h0: r0 <= (i1 | r3); default: r0 <= w4[i0[5:0] +: 26]; endcase
    r1 <= (w2 >>> 3); r1[0 +: 1] <= ((|(r3)) ? w0[22] : $countones(1'h0));
    if ((r3 * r1)) r2 <= (w2[6:0] || $unsigned(w4)); else r2 <= (i1 / 10);
    case (w0[6:0]) 0: r3 <= {(i1 << 31), (i2 > r1)}; 1, 2: r3 <= f1(64'sh7c7feb4d7f5ea684, (w1 ? r1 : i2)); 3'h0: r3 <= $signed(w1); default: r3 <= (i1 + i3[w0[3:0] +: 12]); endcase
  end
  always_comb begin logic [127:0] v; v = ((r3[i4[3:0] +: 4] ? 64'h8000000000000000 : r3[22]) * (r3 % 4)); for (int k=0;k<4;k++) if ((i4[r1 +: 4] && i1)) v = v + (i4 * i1); else v[43] = $signed(r2[i2 +: 37]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
