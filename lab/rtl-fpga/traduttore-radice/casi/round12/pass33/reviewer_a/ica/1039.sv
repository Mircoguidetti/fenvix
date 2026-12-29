module t(input clk, input [15:0] i0, input signed [6:0] i1, input [63:0] i2, input [15:0] i3, input signed [6:0] i4, output [64:0] o0, output signed [15:0] o1, output [32:0] o2, output [15:0] o3, output [32:0] o4, output logic [64:0] c0, output [6:0] qr0, output [6:0] qr1, output [32:0] qr2, output [32:0] qr3);
  logic [6:0] r0;
  logic [6:0] r1;
  logic [32:0] r2;
  logic [32:0] r3;
  function automatic [63:0] f0(input [6:0] x, input signed [6:0] y); f0 = (-{x[y[1:0] +: 3]}); endfunction
  function automatic [63:0] f1(input signed [6:0] x, input [15:0] y); f1 = (7'sh7f < x); if ((~&(y[x[2:0] +: 8]))) f1 = f1 ^ (x[6:4] | x); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (-64'h0); endfunction
  assign o0 = {3{(i4[5] % 10)}};
  assign o1 = (({33'h145b5b198, r0[0], r3[i4[3:0] +: 9]} && (i1 << r0[2:0])) != ((~64'sh8000000000000000) ~^ (r0 ^ i3[7])));
  assign o2 = (r2 - (r3 - (r1 - 64'h95e381c53d97fb7a)));
  wire [15:0] w2 = 33'({i4, i3[13], i3});
  assign o3 = i4;
  wire signed [32:0] w3 = w2[10:0];
  assign o4 = i1;
  wire signed [32:0] w4 = f0(w3[i4[3:0] +: 17], (r3[i0[3:0] +: 5] || r1));
  always_ff @(posedge clk) begin
    r0 <= i1[0:0]; r0[w2[0:0] +: 6] <= 7'(w3);
    if ((i3 << i0[3:0])) r1 <= (16'(i4) >> i2[2:0]); else r1 <= (33'h2cb2a36f > w2);
    if ((i0 >>> r3[2:0])) r2 <= i0[5:5]; else r2 <= (16'sh664 * r3);
    r3 <= f0(({r2, w3[w3[4:0] +: 2], 33'h1590d5a0a} >>> 7), ((i3[15:1] && 16'hc82) & (i4 * i3)));
  end
  always_comb begin logic [64:0] v; v = (-{4{r2[28]}}); for (int k=0;k<4;k++) if ((w4 && 33'h0)) v = v + w4; else v[58] = i4; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
