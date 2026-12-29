module t(input clk, input [199:0] i0, input signed [3:0] i1, input signed [7:0] i2, input [3:0] i3, input [7:0] i4, output signed [31:0] o0, output signed [199:0] o1, output [31:0] o2, output signed [7:0] o3, output signed [7:0] o4, output logic [31:0] c0, output [31:0] qr0, output [39:0] qr1, output [199:0] qr2, output [39:0] qr3);
  logic signed [31:0] r0;
  logic [39:0] r1;
  logic signed [199:0] r2;
  logic signed [39:0] r3;
  function automatic signed [39:0] f0(input [7:0] x, input [199:0] y); f0 = ({x, 40'h634d0c628f, 32'h1} ^ (-x)); endfunction
  function automatic [3:0] f1(input [7:0] x, input [3:0] y); f1 = y; if ((4'h3 > x[1:1])) f1 = f1 ^ x[2:0]; for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (x[5] | x[7:0]); endfunction
  assign o0 = (((i1 <<< i3) + (32'hffffffff - i1[2:1])) - 32'((i3 & i0)));
  wire signed [31:0] w0 = {(i2[6] * r1[39:39]), (i1 ? i4[7] : r1)};
  assign o1 = (((64'h6ba2ee4917cf4817 << i3) & signed'(r3[31])) ? 200'({i1, w0[10], i1[2:0]}) : (~&((~^(i1)))));
  assign o2 = (-$signed(4'sh2));
  wire signed [39:0] w2 = ((-r3) ^ $unsigned(r2[16:12]));
  assign o3 = (&($countones((r0[r2[1:0] +: 26] | r0[30]))));
  wire [39:0] w3 = {(r0[31] > i3[0])};
  assign o4 = (({i2[4:0]} + (r0 % 10)) ? ((-32'hffffffff) | (r1 < w0[20:18])) : (8'(r2) / 10));
  always_ff @(posedge clk) begin
    if ((w2[7] >>> 32)) r0 <= {{r1, w3}}; else r0 <= {i2[0:0], w2[24:2], r2};
    r1 <= ((200'(r2) ^ (i2 + w3)) ~^ (40'h8000000000 + (r0[6] | 8'h0)));
    r2 <= w0;
    r3 <= r3;
  end
  always_comb begin logic [31:0] v; v = i3[0:0]; for (int k=0;k<4;k++) if ((~^(r0))) v = v + (i4[3:0] > 8'h80); else v[3] = {2{r3}}; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
