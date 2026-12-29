module t(input clk, input [0:0] i0, input [2:0] i1, input [0:0] i2, input signed [7:0] i3, input [0:0] i4, output signed [7:0] o0, output [2:0] o1, output [0:0] o2, output [12:0] o3, output [2:0] o4, output logic [31:0] c0, output [0:0] qr0, output [31:0] qr1, output [2:0] qr2, output [7:0] qr3);
  logic [0:0] r0;
  logic [31:0] r1;
  logic signed [2:0] r2;
  logic signed [7:0] r3;
  function automatic [12:0] f0(input signed [0:0] x, input [31:0] y); f0 = (y[1:0] == y[x +: 2]); if ((1'sh1 | x)) f0 = f0 ^ (x * y[y[3:0] +: 14]); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + 3'(x); endfunction
  function automatic [31:0] f1(input signed [31:0] x, input signed [7:0] y); f1 = (y | 1'h1); if ((x || y)) f1 = f1 ^ (x[0] + y); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (32'sh1 ~^ 32'h1); endfunction
  assign o0 = ({{r3, i2, 1'h0}} + (~i3));
  wire [7:0] w0 = {$signed(r0), (r1 || i3)};
  assign o1 = (((r3 == i4) ? (13'sh1ea1 + 1'h0) : (r2[2:0] ~^ i0)) >> 7);
  wire signed [0:0] w1 = $unsigned((w0 >> i1));
  assign o2 = (r1[2] + f1((w0 + r2), (i1 / 7)));
  assign o3 = {(f0(i2, w1) <<< i1)};
  wire [7:0] w3 = signed'({2{w1}});
  assign o4 = (({i3, w0[i3[1:0] +: 2]} * (r0 && i4)) + {2{(~i1[2])}});
  always_ff @(posedge clk) begin
    if ($countones(13'sh126b)) r0 <= ((32'hffffffff | r1) >> w0[3:0]); else r0 <= (i1[2] | r3[1]);
    if ((r3 | i1)) r1 <= (-(r3 ^ i3[6:3])); else r1 <= (r1[20:0] * i4);
    if ((32'h0 + 13'h1)) r2 <= 13'((i4 | 1'h1)); else r2 <= (r1[3:0] | i2);
    r3 <= 1'(r3); r3[i3[1:0] +: 2] <= $signed((r2[2] && r1[15:0]));
  end
  always_comb begin logic [31:0] v; v = (-(i1 <<< r3[2:0])); for (int k=0;k<3;k++) if ((i3 & i1[1:0])) v = v + 32'(13'h592); else v[14] = (r2 ~^ i3); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
