module t(input clk, input signed [64:0] i0, input [63:0] i1, input [15:0] i2, input signed [15:0] i3, input [64:0] i4, output signed [63:0] o0, output signed [64:0] o1, output [64:0] o2, output signed [64:0] o3, output [15:0] o4, output logic [6:0] c0, output [32:0] qr0, output [64:0] qr1, output [63:0] qr2, output [32:0] qr3);
  logic [32:0] r0;
  logic [64:0] r1;
  logic [63:0] r2;
  logic [32:0] r3;
  function automatic signed [15:0] f0(input [6:0] x, input [64:0] y); f0 = ((x * x) - x[3]); endfunction
  function automatic [63:0] f1(input signed [63:0] x, input signed [15:0] y); f1 = (64'she65ba8639111d496 * x[30:0]); if ($unsigned(y)) f1 = f1 ^ (y < y); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (y[1:0] / 4); endfunction
  assign o0 = (~|((~&((r3 / 5)))));
  wire [15:0] w0 = (~^((~r1)));
  assign o1 = (f0({r3, i4}, (r2[28] <<< r1[4:0])) ^ ((w0[8:2] ^ i0) || (w0[i1[0:0] +: 15] << 7)));
  wire [6:0] w1 = 65'({r3, i4});
  assign o2 = 16'({(i0 >>> 33), $unsigned(r3), {i4, i1}});
  wire signed [63:0] w2 = i4;
  assign o3 = $unsigned((7'(r0) << i0[2:0]));
  wire [64:0] w3 = (f0(64'sh0, i0[i0[3:0] +: 38]) | r3);
  assign o4 = 65'(({4{16'sh0}} * (i3[i1[2:0] +: 6] != w0[10])));
  wire [32:0] w4 = (i2 >> 33);
  always_ff @(posedge clk) begin
    case (i1[6:0]) 0: r0 <= ((r3[9:8] >>> 64) == (w2 >>> r3[4:0])); 1, 2: r0 <= 16'((r0 ~^ i1)); 3'sh7: r0 <= (w3[36:0] || i3[1:1]); default: r0 <= (-i0[30:10]); endcase
    r1 <= (r1[56:49] != i4); r1[i0[1:0] +: 59] <= (~r1);
    r2 <= 33'(64'h20cd74095b9cb34c); r2[r0[3:0] +: 42] <= ((w2 && r3[21]) ~^ (w3 | r1));
    r3 <= (i4 == r1); r3[w1[2:0] +: 22] <= (~r2);
  end
  always_comb begin logic [6:0] v; v = {2{(i1 * r1)}}; for (int k=0;k<5;k++) if ((i2 >> i1[4:0])) v = v + (i2[7:1] * r2); else v[2] = (w1[2:0] + 64'h1); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
