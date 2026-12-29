module t(input clk, input signed [0:0] i0, input signed [2:0] i1, input signed [12:0] i2, input signed [12:0] i3, input [2:0] i4, output [0:0] o0, output [31:0] o1, output signed [2:0] o2, output signed [0:0] o3, output [12:0] o4, output logic [0:0] c0, output [12:0] qr0, output [31:0] qr1, output [31:0] qr2, output [31:0] qr3);
  logic signed [12:0] r0;
  logic signed [31:0] r1;
  logic [31:0] r2;
  logic signed [31:0] r3;
  function automatic signed [12:0] f0(input signed [31:0] x, input [2:0] y); f0 = x[28:22]; endfunction
  function automatic [31:0] f1(input [7:0] x, input [0:0] y); f1 = (x * y); if ((y + y)) f1 = f1 ^ (x - x[y +: 6]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (x <<< y); endfunction
  assign o0 = i3[9];
  wire [0:0] w0 = ((i0 != i2) | {i2[i2[0:0] +: 11], r0[1]});
  assign o1 = (((i0 ^ r0[0]) ? $countones(r2) : 3'(w0)) ~^ ((i1 + i3) ~^ {i2, i1}));
  wire signed [7:0] w1 = 8'((!(r0)));
  assign o2 = w0;
  assign o3 = ((signed'(13'h1626) > (r2 < 3'h1)) && (-$countones(i1)));
  assign o4 = ((i1 < r1[31]) >>> i2[2:0]);
  always_ff @(posedge clk) begin
    r0 <= (((1'h1 & i3) <= (~^(i1))) * {(-i2), $unsigned(r3[25])});
    r1 <= w1; r1[i3[1:0] +: 29] <= (i2 / 3);
    r2 <= (r3[3] < i0); r2[i2[3:0] +: 16] <= (f1(w0, i3) * (&(r3[20:20])));
    case (i1) 0: r3 <= w0; 1, 2: r3 <= $signed((i4 - i3)); 3'sh4: r3 <= r0; default: r3 <= 8'(i0); endcase
  end
  always_comb begin logic [0:0] v; v = ((1'sh1 >> 64) ~^ (i1 + r0[w1[1:0] +: 7])); for (int k=0;k<2;k++) if ((i0 ? r3 : r3)) v = v + (w1[1:1] >> r2[6:0]); else v[0] = (r1 ? w0 : r3); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
