module t(input clk, input signed [15:0] i0, input signed [15:0] i1, input [6:0] i2, input [15:0] i3, input signed [6:0] i4, output signed [63:0] o0, output signed [64:0] o1, output signed [63:0] o2, output signed [15:0] o3, output signed [32:0] o4, output logic [32:0] c0, output [64:0] qr0, output [15:0] qr1, output [15:0] qr2, output [64:0] qr3);
  logic signed [64:0] r0;
  logic [15:0] r1;
  logic signed [15:0] r2;
  logic signed [64:0] r3;
  function automatic [32:0] f0(input [6:0] x, input [15:0] y); f0 = (x[y[1:0] +: 1] % 5); if ((y / 7)) f0 = f0 ^ 7'(x); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (x | y); endfunction
  function automatic signed [15:0] f1(input [6:0] x, input signed [32:0] y); f1 = (x ^ 7'h2f); if ((x % 5)) f1 = f1 ^ (y[y[1:0] +: 28] >>> y[2:0]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (&(y[x[1:0] +: 30])); endfunction
  assign o0 = i4;
  assign o1 = i2;
  assign o2 = $signed((33'h1ffffffff % 4));
  wire signed [63:0] w2 = 33'h0;
  assign o3 = (({i1, i0[12:0]} - f0(i1, r1[7])) ^ ($unsigned(w2[58]) ? (i1 >>> 64) : i1));
  assign o4 = ((w2 != (w2 <= i0)) << 1);
  always_ff @(posedge clk) begin
    r0 <= (((r1 ? w2[7:0] : r1[2:2]) & $unsigned(r3[38:7])) & ($signed(r0[i2[4:0] +: 28]) - (!(r1))));
    r1 <= 7'(i1); r1[i0[2:0] +: 4] <= i0[8:0];
    r2 <= 65'(((i2 >> 31) >>> r2[4:0]));
    r3 <= i4; r3[i2[3:0] +: 49] <= ((i3 * r0[w2[4:0] +: 22]) ^ (~r2));
  end
  always_comb begin logic [32:0] v; v = (~(~r0)); for (int k=0;k<2;k++) if ((i4 | i0)) v = v + {r0[36], i1[i2[2:0] +: 8], i0[9:0]}; else v[23] = (r2 ~^ r0); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
