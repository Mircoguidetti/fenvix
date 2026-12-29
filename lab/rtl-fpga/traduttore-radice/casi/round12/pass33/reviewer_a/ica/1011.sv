module t(input clk, input signed [63:0] i0, input [30:0] i1, input [94:0] i2, input [94:0] i3, input signed [63:0] i4, output signed [0:0] o0, output signed [127:0] o1, output [129:0] o2, output signed [63:0] o3, output [63:0] o4, output logic [30:0] c0, output [94:0] qr0, output [129:0] qr1, output [127:0] qr2, output [63:0] qr3);
  logic [94:0] r0;
  logic signed [129:0] r1;
  logic [127:0] r2;
  logic signed [63:0] r3;
  function automatic [0:0] f0(input [94:0] x, input signed [63:0] y); f0 = ((x / 3) * (y << 31)); endfunction
  function automatic signed [30:0] f1(input signed [0:0] x, input signed [30:0] y); f1 = ((y[4] + y) % 4); endfunction
  assign o0 = ((~f1(i2[57:0], 1'h1)) * ((r3 ^ i3[40:0]) ? (~|(r2)) : (r0[53:15] & i4[14:0])));
  assign o1 = r0[82:60];
  wire [0:0] w1 = (signed'(i4) & 64'(i3));
  assign o2 = f0(((~i4) >>> 33), {1{r1}});
  assign o3 = {2{f0(i3, (r1 & i0[i1[4:0] +: 29]))}};
  wire [63:0] w3 = signed'((i1[23:2] <= i2));
  assign o4 = (i1[6:5] < (f1(w1, i3[w3[5:0] +: 16]) <<< w1));
  always_ff @(posedge clk) begin
    case (r1[2:0]) 0: r0 <= ((i1 == i0[39]) || (64'h8000000000000000 <= r1[123])); 1, 2: r0 <= ((~64'sh4ecd7bd247f2bd69) || (i0[40] ^ r3)); 3'h7: r0 <= (r0 >>> 1); default: r0 <= f1(r1, 64'sh0); endcase
    case (i1[6:0]) 0: r1 <= r2; 1, 2: r1 <= (~(i0 | 31'h7fffffff)); 3'sh0: r1 <= (i1[24:2] < r3); default: r1 <= (r0[30:24] ~^ 64'sh1); endcase
    if ((r3 | i4)) r2 <= ((w1 / 7) >> 64); else r2 <= $unsigned(i0[11]);
    if ((i4 > 1'sh0)) r3 <= ((1'sh1 > i3) >> 31); else r3 <= (~w1);
  end
  always_comb begin logic [30:0] v; v = $unsigned((-r0)); for (int k=0;k<3;k++) if ((-i1)) v = v + (i3 - r3); else v[19] = (r0 * i3); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
