module t(input clk, input [63:0] i0, input signed [129:0] i1, input signed [0:0] i2, input [63:0] i3, input signed [129:0] i4, output [0:0] o0, output signed [30:0] o1, output [30:0] o2, output [127:0] o3, output signed [63:0] o4, output logic [129:0] c0, output [129:0] qr0, output [0:0] qr1, output [63:0] qr2, output [129:0] qr3);
  logic signed [129:0] r0;
  logic signed [0:0] r1;
  logic [63:0] r2;
  logic [129:0] r3;
  function automatic [127:0] f0(input [63:0] x, input [63:0] y); f0 = 1'h1; if ((x + y)) f0 = f0 ^ 64'(y[18]); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y[34:18] >> 33); endfunction
  function automatic signed [129:0] f1(input [63:0] x, input signed [129:0] y); f1 = (y <= x); if ({y, y[71:3], y}) f1 = f1 ^ 95'(x[y[4:0] +: 6]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + 130'(y); endfunction
  assign o0 = $unsigned(i1);
  wire signed [63:0] w0 = (-(~i2));
  assign o1 = (-((r3[93:81] >> 1) ~^ {i1, 31'h6be167fe}));
  assign o2 = f1(((r3 <= r2[8]) ? (~^(r2[10:4])) : (64'sh8000000000000000 & i2)), (~&((w0 && r1))));
  wire signed [127:0] w2 = r1;
  assign o3 = ((-$signed(r2[30:0])) + ((r0 + r2) * 1'(r2[i0[4:0] +: 3])));
  wire signed [127:0] w3 = ((~^(i1)) <= (r3 + 64'h1));
  assign o4 = i3[38:12];
  always_ff @(posedge clk) begin
    if ((i2 & r0[118:0])) r0 <= $signed((r2 ? r0[14] : r1)); else r0 <= (r0[92:35] && w0);
    case (r2[6:0]) 0: r1 <= ((i3 != r3) * w0); 1, 2: r1 <= i4; 3'h1: r1 <= (i3[20:0] | i4); default: r1 <= $signed(r2[w0[4:0] +: 27]); endcase
    if (r0) r2 <= ((i1 == r3) >> 3); else r2 <= (i2 != r3[r2[5:0] +: 28]);
    if ((r1 | 64'hffffffffffffffff)) r3 <= ((r0[7:5] ~^ i1[113:27]) * r0[42]); else r3 <= (i2 % 3);
  end
  always_comb begin logic [129:0] v; v = (i3 >>> 31); for (int k=0;k<3;k++) if (64'h6f123c11196581ef) v = v + (i4[101] - w0[25]); else v[46] = (i4[85] >> w3[2:0]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
