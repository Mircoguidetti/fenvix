module t(input clk, input signed [30:0] i0, input [30:0] i1, input signed [63:0] i2, input [94:0] i3, input [30:0] i4, output signed [94:0] o0, output signed [127:0] o1, output [0:0] o2, output [129:0] o3, output signed [129:0] o4, output logic [30:0] c0, output [94:0] qr0, output [94:0] qr1, output [0:0] qr2, output [30:0] qr3);
  logic [94:0] r0;
  logic [94:0] r1;
  logic [0:0] r2;
  logic [30:0] r3;
  function automatic signed [94:0] f0(input [94:0] x, input signed [30:0] y); f0 = (y[23:5] & x); if ((-x[7])) f0 = f0 ^ $signed(y); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (64'h0 && x); endfunction
  function automatic signed [63:0] f1(input signed [129:0] x, input signed [0:0] y); f1 = 130'(x); if ((64'h8000000000000000 ~^ x)) f1 = f1 ^ (y * x); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (x & y); endfunction
  assign o0 = (((^(r0)) <= (i0[5:0] >>> r0[2:0])) * signed'((i4 ~^ r3[i2[3:0] +: 16])));
  assign o1 = (((i2[33:28] ~^ r3[0:0]) - (i0 / 4)) ? {4{(-i3[28:0])}} : ((i0 > r3) << 33));
  assign o2 = ($unsigned((r3 ^ i3)) ^ (i2[51:29] % 5));
  assign o3 = {$signed(64'(64'h1))};
  wire [0:0] w3 = ((i1 * 1'h0) ~^ (64'hffffffffffffffff + r2));
  assign o4 = (~((i2 / 4) << r3[4:0]));
  always_ff @(posedge clk) begin
    if (f0(31'sh40000000, r0)) r0 <= ((r3[0] < i1[12:10]) % 7); else r0 <= (w3 ? r1 : r0);
    case (i3[6:0]) 0: r1 <= f0((i2 - r1[83:17]), f0(r0, r3[i0[3:0] +: 14])); 1, 2: r1 <= (~(i1[r3[3:0] +: 6] - r1)); 3'h0: r1 <= 130'(r0); default: r1 <= 64'(i4[19:4]); endcase
    r2 <= (i3 ^ r2); r2[0 +: 1] <= ((r3[i4[3:0] +: 15] ? r0 : i3) / 7);
    if ((r3[i1[2:0] +: 18] ~^ i0)) r3 <= ((r3[i2[2:0] +: 21] + r2) | (i1 % 4)); else r3 <= f0(r2, i2[r1[4:0] +: 20]);
  end
  always_comb begin logic [30:0] v; v = f1(f1(i1[24:0], i1), (i0 + r1[8])); for (int k=0;k<3;k++) if ((i0[7:0] - r1)) v = v + {i4}; else v[19] = (r1 && r2); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
