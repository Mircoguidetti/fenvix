module t(input clk, input [2:0] i0, input signed [7:0] i1, input [12:0] i2, input [12:0] i3, input signed [7:0] i4, output signed [2:0] o0, output signed [0:0] o1, output signed [31:0] o2, output [12:0] o3, output [31:0] o4, output logic [12:0] c0, output [12:0] qr0, output [7:0] qr1, output [12:0] qr2, output [0:0] qr3);
  logic [12:0] r0;
  logic signed [7:0] r1;
  logic signed [12:0] r2;
  logic [0:0] r3;
  function automatic [0:0] f0(input signed [7:0] x, input [0:0] y); f0 = y; endfunction
  function automatic signed [2:0] f1(input [2:0] x, input [31:0] y); f1 = (x[1:0] ? y : x); if ((y | x)) f1 = f1 ^ (y ~^ x); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + y; endfunction
  assign o0 = r1;
  assign o1 = ((~(i2 / 5)) + 13'sh1);
  assign o2 = (-({1'h1} < (r1 + r2[4])));
  assign o3 = r3;
  assign o4 = {((-i0[0:0]) ? (r1 & 3'h4) : (i0 || r0[10:0]))};
  always_ff @(posedge clk) begin
    r0 <= {3'h0, i1}; r0[i2[2:0] +: 4] <= ((8'hff == i2[r0[1:0] +: 9]) == (i2[1] & i2[12:11]));
    if ((r3 >= 13'h137)) r1 <= ((i3[12] ^ i1) || (r1 & r0)); else r1 <= (8'h1 ~^ r0);
    r2 <= $countones(f1((i1[5:0] > r3), 32'(i1)));
    case (i1[6:0]) 0: r3 <= $unsigned((i0[2:1] | r1)); 1, 2: r3 <= {{2{i0}}, (i1 >>> 64), {i2, r3}}; 3'h3: r3 <= (13'sh5e5 >= r2); default: r3 <= (i3 >> 64); endcase
  end
  always_comb begin logic [12:0] v; v = ((i0 >> 64) > (i1[7] >= i2)); for (int k=0;k<2;k++) if ((i4 >> 3)) v = v + $unsigned(r1); else v[1] = (i0 - i4); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
