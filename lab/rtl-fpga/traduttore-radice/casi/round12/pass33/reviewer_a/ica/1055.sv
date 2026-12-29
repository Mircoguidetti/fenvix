module t(input clk, input signed [0:0] i0, input [31:0] i1, input [12:0] i2, input [12:0] i3, input signed [12:0] i4, output [0:0] o0, output [12:0] o1, output signed [31:0] o2, output signed [0:0] o3, output signed [12:0] o4, output logic [7:0] c0, output [7:0] qr0, output [31:0] qr1, output [2:0] qr2, output [2:0] qr3);
  logic [7:0] r0;
  logic [31:0] r1;
  logic [2:0] r2;
  logic [2:0] r3;
  function automatic signed [7:0] f0(input [2:0] x, input [12:0] y); f0 = (-(x[0:0] <= x)); endfunction
  function automatic signed [31:0] f1(input signed [7:0] x, input signed [31:0] y); f1 = (-(x <= x)); endfunction
  assign o0 = {(13'(r3) * (i0 * 32'sh1))};
  assign o1 = f1(((1'h1 / 7) == (i3 & i0)), ($countones(r1[1]) + (~32'hd8ca76a)));
  wire [12:0] w1 = $unsigned(r3[1]);
  assign o2 = $signed(((i2 + r2) / 7));
  wire signed [12:0] w2 = $unsigned(i0);
  assign o3 = (((i2[r2[0:0] +: 12] ~^ i1) ? (r3[0:0] || r2) : (r1[9] ? i4[9:0] : w2[1:0])) != ((i4[9] % 3) * (i1 != i0)));
  assign o4 = (r3[1:1] & (~(r2 * r2[2:0])));
  always_ff @(posedge clk) begin
    case (i0) 0: r0 <= ((32'h80000000 ? 1'h1 : r2[2]) <<< r2); 1, 2: r0 <= {i2, {i4}, {i0}}; 3'h7: r0 <= (i0 - i1); default: r0 <= $countones(8'h80); endcase
    r1 <= (w2 & $unsigned($unsigned(i3[12:0])));
    r2 <= ({3{$unsigned(i2)}} >= ((i1 >>> r3) ^ $signed(32'h0)));
    r3 <= (i3 && 1'h1); r3[r0[0:0] +: 2] <= ((i1 * 3'h7) || (i4[9] ^ r3));
  end
  always_comb begin logic [7:0] v; v = 13'((i0 || r1)); for (int k=0;k<4;k++) if ($unsigned(r3[0:0])) v = v + (r2[1:0] ? i1 : i0); else v[0] = (~i0); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
