module t(input clk, input signed [31:0] i0, input [3:0] i1, input signed [7:0] i2, input signed [199:0] i3, input [39:0] i4, output signed [3:0] o0, output [7:0] o1, output signed [3:0] o2, output signed [39:0] o3, output [39:0] o4, output logic [3:0] c0, output [39:0] qr0, output [7:0] qr1, output [39:0] qr2, output [39:0] qr3);
  logic [39:0] r0;
  logic [7:0] r1;
  logic [39:0] r2;
  logic signed [39:0] r3;
  function automatic [7:0] f0(input signed [7:0] x, input [199:0] y); f0 = 8'(8'h84); if ((~32'sh1)) f0 = f0 ^ (x >= y); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (x[7:4] & 64'heed68d13498e9dfc); endfunction
  function automatic [3:0] f1(input [7:0] x, input signed [39:0] y); f1 = 32'(y[10:3]); if ({y[22:0]}) f1 = f1 ^ $signed(y[x[4:0] +: 8]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + $signed(32'sh1); endfunction
  assign o0 = (r2[34:0] ? ((i3 - i3[74:0]) % 10) : (&((r0 << 7))));
  wire [7:0] w0 = (~(40'sh0 * i2));
  assign o1 = {($unsigned(r0) * (^(32'h7bd7ae86))), i2[5:0], ((r3 & r0) ~^ (r3 - i0))};
  wire [199:0] w1 = {3{(r2 / 4)}};
  assign o2 = i2;
  wire [39:0] w2 = (i1 * (i1 % 4));
  assign o3 = {3{{(40'h6c094e90b4 / 7), (w0[i3[0:0] +: 7] ? w2 : r3[11:0]), (i0[30] ^ i4[i3[4:0] +: 9])}}};
  wire [199:0] w3 = signed'((w2[21] + i3[165:0]));
  assign o4 = ({4{(w3[111:0] ~^ w3)}} * {(r1 * w1)});
  wire [7:0] w4 = (|((w3 && i1)));
  always_ff @(posedge clk) begin
    r0 <= (r2 >> 31);
    r1 <= (~((i4[28:25] ^ w4) % 4));
    r2 <= (((w0[7] << r0[2:0]) + (w2 - 4'h0)) + ((r2 * w2) >> 33));
    if (f1(64'h8000000000000000, w3[60:0])) r3 <= (~(|(w4))); else r3 <= (w2[28:0] | 64'h59c74d55f6bcbe1a);
  end
  always_comb begin logic [3:0] v; v = 200'((~8'h80)); for (int k=0;k<3;k++) if ((w1[5] % 10)) v = v + (i2 || i2); else v[3] = $countones(i1); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
