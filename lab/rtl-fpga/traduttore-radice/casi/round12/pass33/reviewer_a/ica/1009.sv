module t(input clk, input [6:0] i0, input [6:0] i1, input [63:0] i2, input [15:0] i3, input signed [15:0] i4, output [15:0] o0, output [32:0] o1, output [6:0] o2, output [6:0] o3, output [32:0] o4, output logic [64:0] c0, output [6:0] qr0, output [15:0] qr1, output [63:0] qr2, output [6:0] qr3);
  logic signed [6:0] r0;
  logic [15:0] r1;
  logic signed [63:0] r2;
  logic [6:0] r3;
  function automatic [32:0] f0(input signed [63:0] x, input [15:0] y); f0 = signed'(x); if ((~&(y[y[2:0] +: 2]))) f0 = f0 ^ {x[43:20]}; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + x; endfunction
  function automatic signed [32:0] f1(input signed [32:0] x, input [64:0] y); f1 = {3{$signed(33'h100000000)}}; endfunction
  assign o0 = 65'(((i4[1:1] ? r2[58:34] : r2) >>> 7));
  assign o1 = ($signed((r3 >>> r1[6:0])) + 7'((-64'h1)));
  assign o2 = (7'((!(i0))) & i0[i0[1:0] +: 1]);
  wire [32:0] w2 = r2[r3[4:0] +: 11];
  assign o3 = i4[12:0];
  wire signed [64:0] w3 = {(i4 ? i2[14:0] : i2[r1[5:0] +: 1]), (33'h1 >> 33), (r1[i1[0:0] +: 15] > i3)};
  assign o4 = (7'({i3}) ? $unsigned((r2 != r3)) : ({i1} + (i4 & 16'h5bb7)));
  always_ff @(posedge clk) begin
    r0 <= {r2}; r0[r2[1:0] +: 1] <= ((r0[3:2] && r3) | (r1[11] + i4));
    if ((r1 ^ r0)) r1 <= ($unsigned(r1) & {16'hffff}); else r1 <= 65'(i3);
    r2 <= {4{(~{r0})}};
    if ((r2 != 33'h1ffffffff)) r3 <= ((w3 || i1) & (r1 & 16'h9615)); else r3 <= (i4 && w2);
  end
  always_comb begin logic [64:0] v; v = ((r2 % 7) == {3{i2}}); for (int k=0;k<3;k++) if ($unsigned(r3)) v = v + $unsigned(i4[i3[2:0] +: 4]); else v[30] = 33'(w2[r3[3:0] +: 11]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
