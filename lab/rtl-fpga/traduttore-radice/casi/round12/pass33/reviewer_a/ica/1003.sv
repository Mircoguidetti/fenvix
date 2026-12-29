module t(input clk, input signed [199:0] i0, input [39:0] i1, input [39:0] i2, input signed [31:0] i3, input [199:0] i4, output signed [199:0] o0, output [31:0] o1, output [31:0] o2, output signed [199:0] o3, output signed [39:0] o4, output logic [3:0] c0, output [3:0] qr0, output [31:0] qr1, output [199:0] qr2, output [3:0] qr3);
  logic [3:0] r0;
  logic [31:0] r1;
  logic [199:0] r2;
  logic [3:0] r3;
  function automatic [199:0] f0(input [199:0] x, input signed [31:0] y); f0 = {y[y[2:0] +: 25]}; if ((y >> x[3:0])) f0 = f0 ^ 32'(y[y[3:0] +: 10]); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (40'sh1 <<< y[4:0]); endfunction
  function automatic [199:0] f1(input [39:0] x, input [7:0] y); f1 = x[32:0]; endfunction
  assign o0 = $unsigned(((i4[i0[6:0] +: 4] < 4'h1) / 5));
  assign o1 = (((r0[3:0] < 64'sh8000000000000000) ^ (i0[173] >>> 3)) ? ((i3[23:0] + i0) * {i2}) : ((r0[1:1] != r1) <<< i0[3:0]));
  wire [31:0] w1 = ((8'h0 | r2) % 10);
  assign o2 = {(f0(r0, w1) == {3{r1}}), r3};
  wire [39:0] w2 = i4;
  assign o3 = ((-(i0 >>> i2[4:0])) * {1{(i1 != r0)}});
  wire [39:0] w3 = (~(i4 ^ i4[w1[6:0] +: 29]));
  assign o4 = (((w1 * w3[0]) - (i3 << 1)) ? {(-i2), (w1 * r3[3:3])} : 8'((w2 >> 31)));
  always_ff @(posedge clk) begin
    r0 <= (4'shf <<< r3); r0[0 +: 4] <= ((i1 | i0) | 40'(r1));
    case (w2[2:0]) 0: r1 <= ((w2 << 31) * (r2 < 4'h7)); 1, 2: r1 <= ((w2[20:16] - 32'h1) - (r3 ~^ w1[10:1])); 3'sh7: r1 <= i2; default: r1 <= (w1[r1[3:0] +: 10] ~^ w3); endcase
    case (i1[6:0]) 0: r2 <= r2; 1, 2: r2 <= $unsigned((i1[31:0] >= r3[2:0])); 3'h7: r2 <= {64'sh8000000000000000, i0}; default: r2 <= f1(i1[12:9], r0); endcase
    r3 <= (40'({1{r1}}) - $countones({r3, w1[w2[2:0] +: 24], r2}));
  end
  always_comb begin logic [3:0] v; v = r3; for (int k=0;k<4;k++) if ((w2 != w1[16])) v = v + f0(i0, i4); else v[0] = {w2[35], w2}; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
