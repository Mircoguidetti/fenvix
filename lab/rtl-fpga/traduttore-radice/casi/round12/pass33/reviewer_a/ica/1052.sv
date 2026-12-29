module t(input clk, input signed [6:0] i0, input [63:0] i1, input signed [32:0] i2, input [15:0] i3, input signed [64:0] i4, output [63:0] o0, output signed [64:0] o1, output [6:0] o2, output signed [64:0] o3, output signed [32:0] o4, output logic [6:0] c0, output [32:0] qr0, output [64:0] qr1, output [63:0] qr2, output [32:0] qr3);
  logic [32:0] r0;
  logic signed [64:0] r1;
  logic signed [63:0] r2;
  logic signed [32:0] r3;
  function automatic [15:0] f0(input [15:0] x, input signed [6:0] y); f0 = (~y[y[1:0] +: 1]); if ({4{x[10]}}) f0 = f0 ^ (~x); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y[4:0] & y); endfunction
  function automatic [63:0] f1(input signed [6:0] x, input [64:0] y); f1 = {(y[2:0] & x[x[0:0] +: 5]), $unsigned(y[37:0])}; endfunction
  assign o0 = (f1($unsigned(i4), (-i2[i0[3:0] +: 7])) || ((-r3[10:1]) > (r0 >= i4)));
  wire signed [32:0] w0 = {7'(i2), {r1}, i0[3]};
  assign o1 = ((7'(r2) | $unsigned(w0)) ? $countones(r2) : i4);
  assign o2 = {4{(~(i3[12:0] * w0))}};
  assign o3 = {{(r2 | r3[25:0]), $countones(r3)}};
  wire [32:0] w3 = ((r2[12:12] + 64'h0) >>> 7);
  assign o4 = (((i1 != i0) | (~|(w0))) < (i1 != (~r2)));
  wire [15:0] w4 = (-(r0[24:8] / 10));
  always_ff @(posedge clk) begin
    r0 <= (~((w4[14:0] - i3[2:0]) % 10));
    r1 <= (((i1 - i1) ? (~64'h1) : r1) - (16'(64'shffffffffffffffff) * (64'h0 ~^ i4)));
    r2 <= (i3[i3[0:0] +: 15] > w4); r2[r2[3:0] +: 41] <= {(w3[1] ? i4 : 33'hb2f1b717), (r2 + r2[3:3]), $signed(w0)};
    r3 <= (~r2); r3[r0[2:0] +: 23] <= ((r3 * 16'sh1) >>> w0[6:0]);
  end
  always_comb begin logic [6:0] v; v = {3{{2{r3}}}}; for (int k=0;k<5;k++) if ({64'h1}) v = v + (~i2); else v[3] = {r3[6:1]}; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
