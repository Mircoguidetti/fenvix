module t(input clk, input signed [15:0] i0, input [32:0] i1, input signed [63:0] i2, input [32:0] i3, input [63:0] i4, output signed [32:0] o0, output signed [63:0] o1, output signed [6:0] o2, output [15:0] o3, output signed [64:0] o4, output logic [15:0] c0, output [32:0] qr0, output [64:0] qr1, output [32:0] qr2, output [6:0] qr3);
  logic [32:0] r0;
  logic [64:0] r1;
  logic signed [32:0] r2;
  logic signed [6:0] r3;
  function automatic signed [64:0] f0(input [63:0] x, input [64:0] y); f0 = (&({x[43:0], x, y})); endfunction
  function automatic [15:0] f1(input signed [15:0] x, input signed [15:0] y); f1 = {x}; if ((16'h0 * y)) f1 = f1 ^ $unsigned(y); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (~x); endfunction
  assign o0 = (r0[r3[0:0] +: 31] << i2[2:0]);
  wire [63:0] w0 = ((-i3) <<< r2[6:0]);
  assign o1 = (w0[32] ? w0 : ((i4[62:0] || i3) % 5));
  wire signed [6:0] w1 = signed'($signed(w0));
  assign o2 = (signed'((i2 < i0[i0[1:0] +: 11])) == ((~i3[5:0]) * (i3[26:17] ^ 64'h35e4d76b78600b8d)));
  assign o3 = (((w0[34:0] | r2) + i0[7:5]) > ((r2 << w1[2:0]) * {2{64'hffffffffffffffff}}));
  wire [64:0] w3 = ({r3, i3, r1} | i0[1:0]);
  assign o4 = (((16'h0 | i1) || {w3, 64'sh1, i4[29:0]}) - (~|((64'hffffffffffffffff | i4))));
  always_ff @(posedge clk) begin
    r0 <= (-i3); r0[i1[3:0] +: 9] <= ((7'h7f ^ i4[3:0]) <= w0);
    r1 <= {3{(~(i1 / 7))}};
    r2 <= $countones(r2); r2[w0[0:0] +: 31] <= f0($countones(r0[i2[2:0] +: 22]), (i0[r0[1:0] +: 11] - i4[41:28]));
    r3 <= (-i1); r3[0 +: 7] <= ({4{16'h0}} - (i4 + r3));
  end
  always_comb begin logic [15:0] v; v = r2; for (int k=0;k<5;k++) if ((i2 != r1[44:40])) v = v + (~|(w0[14])); else v[0] = (r1 || i0[4]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
