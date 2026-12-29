module t(input clk, input [199:0] i0, input signed [31:0] i1, input signed [39:0] i2, input [31:0] i3, input signed [31:0] i4, output [3:0] o0, output [39:0] o1, output [31:0] o2, output signed [7:0] o3, output signed [7:0] o4, output logic [31:0] c0, output [7:0] qr0, output [199:0] qr1, output [31:0] qr2, output [199:0] qr3);
  logic signed [7:0] r0;
  logic [199:0] r1;
  logic [31:0] r2;
  logic [199:0] r3;
  function automatic signed [7:0] f0(input signed [3:0] x, input [199:0] y); f0 = $signed(x); if ((y != y[73])) f0 = f0 ^ (-x); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (~|(x)); endfunction
  function automatic signed [199:0] f1(input [31:0] x, input [39:0] y); f1 = $unsigned((x[27:0] << 1)); endfunction
  assign o0 = 4'sh6;
  wire signed [31:0] w0 = $unsigned((r2 ? i1[i1[2:0] +: 23] : r0));
  assign o1 = (((i4 <= i4) <<< i1[4:0]) ~^ (r2 && $unsigned(r3[40:15])));
  wire signed [199:0] w1 = 8'((i3 ^ r0));
  assign o2 = signed'(40'h5f02b32f7a);
  wire [39:0] w2 = ((32'h0 & i1[9:8]) * (~8'hb4));
  assign o3 = (~|(40'((~|(r3)))));
  wire [7:0] w3 = i4[21:0];
  assign o4 = ((32'(i1[12:0]) | {1{r1}}) | ($countones(i0) & $countones(w2)));
  wire signed [3:0] w4 = {4{(4'h5 ^ r0[5:0])}};
  always_ff @(posedge clk) begin
    r0 <= (i0 % 3); r0[w0[1:0] +: 5] <= w3;
    r1 <= w3[3:3];
    case (r0[6:0]) 0: r2 <= (32'(4'h9) > (w0 != r2)); 1, 2: r2 <= {(w1[197] ? i3 : 32'shffffffff), 200'(r1)}; 3'h0: r2 <= (w4[w1[1:0] +: 1] * i2[12:0]); default: r2 <= w3; endcase
    if ((i2 / 10)) r3 <= $signed((32'hed2ddbae * w3[3:3])); else r3 <= (i0[155:0] < w4[0:0]);
  end
  always_comb begin logic [31:0] v; v = ((w1 | i1[29]) ~^ (i0[51] ? i2 : w1)); for (int k=0;k<5;k++) if ((i4[9:0] || 64'sh1)) v = v + 40'(i1); else v[5] = (~^(i2)); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
