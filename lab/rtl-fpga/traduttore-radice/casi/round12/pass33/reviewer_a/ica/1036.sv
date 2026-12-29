module t(input clk, input [3:0] i0, input signed [3:0] i1, input signed [39:0] i2, input signed [31:0] i3, input [3:0] i4, output [3:0] o0, output signed [199:0] o1, output signed [199:0] o2, output signed [3:0] o3, output [3:0] o4, output logic [3:0] c0, output [31:0] qr0, output [31:0] qr1, output [7:0] qr2, output [199:0] qr3);
  logic [31:0] r0;
  logic [31:0] r1;
  logic [7:0] r2;
  logic signed [199:0] r3;
  function automatic [7:0] f0(input signed [3:0] x, input [31:0] y); f0 = (x & y[11:0]); if ((y ^ x)) f0 = f0 ^ {8'h80}; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + $unsigned(x); endfunction
  function automatic [3:0] f1(input signed [3:0] x, input [7:0] y); f1 = (~&(x)); if ((x * y)) f1 = f1 ^ (^(y[6:1])); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (y != y); endfunction
  assign o0 = {{(i2 / 5), {r1[30:0], 40'h0}}, (-(~i4[3:3]))};
  assign o1 = $unsigned(((i1[0:0] || r2) ~^ (i2 + r0)));
  assign o2 = (~$unsigned((r0 & i2)));
  wire [7:0] w2 = r0[i1[3:0] +: 8];
  assign o3 = (w2 ^ {(~^(r2)), {1{i0}}});
  assign o4 = ((signed'(i2[21:18]) ^ (r1 & i4[3:0])) - (200'(64'hffffffffffffffff) + (r2 & 32'hbf48bc1f)));
  wire [3:0] w4 = ({4{r1}} ~^ (40'shffffffffff ? r2[7:0] : i4));
  always_ff @(posedge clk) begin
    r0 <= (({4{w2[i0[1:0] +: 5]}} || {4{r0[1:1]}}) || ((r0 != 4'h0) & (r0[27:0] | i0)));
    r1 <= {((r1 | w4[2:0]) <= (w2[3:0] <<< r1[4:0])), ({i3[r1[1:0] +: 27], i1[2:0], w4} || (r2[7:0] || r2[7:5]))};
    if ((~i1[2])) r2 <= {8'hff}; else r2 <= {r0, i1, i2};
    if (32'(i2)) r3 <= r2[3:2]; else r3 <= i1;
  end
  always_comb begin logic [3:0] v; v = $unsigned(8'(i0)); for (int k=0;k<5;k++) if ((r0 | w4)) v = v + w2; else v[2] = (i1[3:0] || i0); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
