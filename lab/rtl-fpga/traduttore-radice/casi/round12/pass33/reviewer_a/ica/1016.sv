module t(input clk, input signed [129:0] i0, input [63:0] i1, input [30:0] i2, input signed [129:0] i3, input signed [94:0] i4, output [127:0] o0, output signed [129:0] o1, output signed [129:0] o2, output [63:0] o3, output [63:0] o4, output logic [30:0] c0, output [127:0] qr0, output [94:0] qr1, output [94:0] qr2, output [127:0] qr3);
  logic [127:0] r0;
  logic [94:0] r1;
  logic [94:0] r2;
  logic [127:0] r3;
  function automatic signed [63:0] f0(input [0:0] x, input signed [63:0] y); f0 = {y}; if ((y * x)) f0 = f0 ^ {4{31'h40000000}}; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y[9:0] >>> y[6:0]); endfunction
  function automatic [0:0] f1(input signed [30:0] x, input [129:0] y); f1 = (y << 1); if ($unsigned(y)) f1 = f1 ^ (y ~^ x); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (-y[11:0]); endfunction
  assign o0 = (-$unsigned((i0[108:0] >>> 32)));
  assign o1 = {3{((r0 || i2) + (64'hc852b6dbca701c65 == i2[28:0]))}};
  wire signed [94:0] w1 = ((64'h8000000000000000 / 4) ~^ (i0 ? i3[58:56] : i4[76:12]));
  assign o2 = (((i0 ^ 64'h7af86d705dfc3052) != r3[39:35]) <= ((i2 != i0) << i2[4:0]));
  assign o3 = ((1'h0 ^ 64'hffffffffffffffff) >>> 33);
  wire signed [127:0] w3 = (130'(r2) | (31'h7fffffff * i3[80:72]));
  assign o4 = (i2 || ({3{31'h7fffffff}} - (w1[75] + w3[102])));
  wire signed [30:0] w4 = $countones(r3);
  always_ff @(posedge clk) begin
    r0 <= (((i1[i0[3:0] +: 34] << 31) ^ 31'(r1)) ~^ r0[8]);
    r1 <= $unsigned(signed'($countones(i0)));
    r2 <= (i4 >> 31); r2[w4[3:0] +: 74] <= ($countones(1'h1) ? $signed(64'hffffffffffffffff) : $signed(r1));
    if (31'h7fffffff) r3 <= 1'($signed(r1[87:0])); else r3 <= (w3[76:35] - 64'she148430036ee8ec8);
  end
  always_comb begin logic [30:0] v; v = (~^((|(i1)))); for (int k=0;k<3;k++) if ((64'shffffffffffffffff >= r0)) v = v + (|(r2)); else v[18] = (i2 % 7); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
