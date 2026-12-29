module t(input clk, input [31:0] i0, input [0:0] i1, input [31:0] i2, input signed [2:0] i3, input [12:0] i4, output [2:0] o0, output [2:0] o1, output [2:0] o2, output [7:0] o3, output signed [7:0] o4, output logic [31:0] c0, output [31:0] qr0, output [31:0] qr1, output [2:0] qr2, output [2:0] qr3);
  logic [31:0] r0;
  logic signed [31:0] r1;
  logic signed [2:0] r2;
  logic [2:0] r3;
  function automatic signed [12:0] f0(input signed [12:0] x, input signed [0:0] y); f0 = $signed(y); if ((~y)) f0 = f0 ^ (~y); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + $unsigned(x); endfunction
  function automatic signed [7:0] f1(input [7:0] x, input [2:0] y); f1 = $signed(x[2:2]); if ($signed(x)) f1 = f1 ^ (y >>> x[6:0]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + signed'(3'h7); endfunction
  assign o0 = ((r1[23:16] * (r0[r0[2:0] +: 21] >= i1)) ~^ i4);
  wire [2:0] w0 = ((~&(r3[1])) != (i2 - r1));
  assign o1 = 3'(8'(1'sh0));
  wire [2:0] w1 = (f1(i3[2], i0) * 32'h80000000);
  assign o2 = 3'h0;
  wire [12:0] w2 = ({3{i4}} ? {r1} : (3'h0 ? i1 : w1));
  assign o3 = (3'h4 * ((w1 || r0) ^ 13'sh0));
  wire signed [12:0] w3 = ({i0, r3[2], i2} ~^ {r0, i4[7:0], i4[12]});
  assign o4 = w1;
  wire signed [0:0] w4 = ({w1} * (w2[i1 +: 11] || 13'sh1fff));
  always_ff @(posedge clk) begin
    r0 <= (r0[8:0] & i4); r0[w3[3:0] +: 3] <= (w4 <= (-r3));
    r1 <= r2; r1[r1[1:0] +: 26] <= ($signed(r3) >>> 7);
    r2 <= (-13'h1); r2[w1[0:0] +: 2] <= {{1{i1}}, (i4 << i4[4:0])};
    if ((i1 * i0)) r3 <= r3; else r3 <= (i4 >>> 31);
  end
  always_comb begin logic [31:0] v; v = $unsigned((w0[2] <<< i3)); for (int k=0;k<3;k++) if ((i0[31:12] > w1)) v = v + {w3}; else v[7] = {2{i4}}; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
