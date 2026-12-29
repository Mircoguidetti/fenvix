module t(input clk, input [39:0] i0, input [199:0] i1, input signed [31:0] i2, input [7:0] i3, input [199:0] i4, output [7:0] o0, output [3:0] o1, output [31:0] o2, output [199:0] o3, output signed [199:0] o4, output logic [31:0] c0, output [31:0] qr0, output [3:0] qr1, output [199:0] qr2, output [31:0] qr3);
  logic [31:0] r0;
  logic [3:0] r1;
  logic [199:0] r2;
  logic [31:0] r3;
  function automatic signed [31:0] f0(input signed [31:0] x, input signed [31:0] y); f0 = (y << y[4:0]); if ((y ? y : x)) f0 = f0 ^ $signed(x); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (x[0:0] / 7); endfunction
  function automatic signed [7:0] f1(input signed [3:0] x, input signed [39:0] y); f1 = (y * x); if ((y[33:0] ^ y[23:21])) f1 = f1 ^ $unsigned(y[20:0]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + x; endfunction
  assign o0 = {signed'(f0(64'sh1, 32'sh0)), (~^((32'h80000000 >> 3))), $signed({i3})};
  assign o1 = r1[2:0];
  wire signed [199:0] w1 = ((i1[126:0] & i2) || (i2 >>> r2[6:0]));
  assign o2 = (f1((i1 % 7), $countones(w1)) != f0((~r1), (i0[27:15] / 4)));
  assign o3 = (i4 | {4{(i1[180:166] | 64'h2ac66d57066f4e87)}});
  wire [3:0] w3 = (-f1(r1, i4));
  assign o4 = f1(((w3 & i4) | i3[r1[0:0] +: 6]), {{w3, 8'sh0, i2}});
  wire signed [39:0] w4 = {(r0 + i1[i1[6:0] +: 35])};
  always_ff @(posedge clk) begin
    if ((i3 >> r1)) r0 <= {2{w1}}; else r0 <= 200'(i4[56:37]);
    r1 <= f1(i1, i4); r1[0 +: 4] <= 40'(8'h1);
    r2 <= (i1[101:90] ? w1 : r2); r2[i2[1:0] +: 195] <= r1[2:0];
    r3 <= (~((4'hc | r3) ? (64'h0 == i4) : 8'(i2)));
  end
  always_comb begin logic [31:0] v; v = i0[7:7]; for (int k=0;k<4;k++) if ((w4[2] ^ r2)) v = v + {r2, r3, i2}; else v[24] = i4; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
