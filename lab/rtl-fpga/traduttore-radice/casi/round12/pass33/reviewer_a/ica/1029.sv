module t(input clk, input [129:0] i0, input [30:0] i1, input [127:0] i2, input [127:0] i3, input [63:0] i4, output [0:0] o0, output [94:0] o1, output signed [30:0] o2, output [0:0] o3, output signed [129:0] o4, output logic [127:0] c0, output [63:0] qr0, output [0:0] qr1, output [63:0] qr2, output [127:0] qr3);
  logic [63:0] r0;
  logic signed [0:0] r1;
  logic [63:0] r2;
  logic [127:0] r3;
  function automatic signed [94:0] f0(input signed [127:0] x, input [129:0] y); f0 = ((x ~^ y) - $unsigned(x)); endfunction
  function automatic signed [129:0] f1(input [0:0] x, input [129:0] y); f1 = x; endfunction
  assign o0 = i0[i0[5:0] +: 12];
  assign o1 = $unsigned(((r1 ? i0[70] : i0[108]) ~^ (r0 & 64'h8000000000000000)));
  wire [63:0] w1 = ((i3[39] - r0[55:48]) ? (i0 <<< r3[4:0]) : f0(i3, i2[31:6]));
  assign o2 = (({1{r2}} ? {r2, r1, r1} : (w1 >> r1)) / 3);
  assign o3 = ((128'(r0) >>> 32) != ((r0[26:20] || 64'hffffffffffffffff) & 31'(i3[29])));
  wire signed [63:0] w3 = ((r0 > 64'hc5b8aecbe28c603) * $countones(i1));
  assign o4 = (((w1 >> r1) % 5) & ((i1 ~^ r2) & (64'h1 | i4[52:0])));
  always_ff @(posedge clk) begin
    r0 <= (w3 ~^ 31'sh0); r0[w3[4:0] +: 33] <= ((r3[74:0] * i1[0]) != r2[54]);
    if ({i3[33], i4[29]}) r1 <= (r0 * (r2 ? r3[61] : w3[55:0])); else r1 <= i1[9:5];
    r2 <= $signed(i0); r2[r0[1:0] +: 58] <= ((i4 << 7) & {i4, i4});
    r3 <= (((w3 >>> 32) * (r0 & i4)) & f0((w3 ^ r1), i4));
  end
  always_comb begin logic [127:0] v; v = (|((~i0))); for (int k=0;k<5;k++) if (r0[43]) v = v + (v ^ w1); else v[31] = r2; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
