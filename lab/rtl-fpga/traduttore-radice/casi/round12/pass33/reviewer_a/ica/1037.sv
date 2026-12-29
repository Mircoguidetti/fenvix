module t(input clk, input [12:0] i0, input signed [0:0] i1, input [7:0] i2, input signed [31:0] i3, input [2:0] i4, output signed [12:0] o0, output [0:0] o1, output [2:0] o2, output signed [31:0] o3, output [12:0] o4, output logic [2:0] c0, output [0:0] qr0, output [7:0] qr1, output [0:0] qr2, output [12:0] qr3);
  logic [0:0] r0;
  logic signed [7:0] r1;
  logic signed [0:0] r2;
  logic [12:0] r3;
  function automatic [12:0] f0(input signed [7:0] x, input [0:0] y); f0 = (y >> 3); if ((y * y)) f0 = f0 ^ (8'hff | x[3]); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + {3{y}}; endfunction
  function automatic [0:0] f1(input signed [0:0] x, input signed [12:0] y); f1 = x; endfunction
  assign o0 = ((13'(i3) != (r1[7:0] - r1[2:1])) ~^ i2[0]);
  wire [7:0] w0 = 1'h0;
  assign o1 = ((-(3'sh3 ^ i0)) ~^ $signed((r1[0:0] + i1)));
  assign o2 = (1'((13'h412 | 13'h18ff)) << i2[6:0]);
  assign o3 = (-(-(~i1)));
  assign o4 = i1;
  always_ff @(posedge clk) begin
    if ((i3 != i0)) r0 <= $unsigned(8'h1a); else r0 <= {r1, w0};
    if ((i0 ? i0 : r2)) r1 <= (~(r2 || i4)); else r1 <= (r2 <<< r3[6:0]);
    r2 <= f1(i4, i4); r2[0 +: 1] <= ((i0 ~^ i4[1:1]) ? w0 : r1);
    if (i0) r3 <= ((i2 + r3) != (r2 - i2)); else r3 <= (r0 ? r1 : r0);
  end
  always_comb begin logic [2:0] v; v = (~^((i4 + 8'h2d))); for (int k=0;k<5;k++) if ((i0 >> 3)) v = v + (i4 > i2[2:2]); else v[0] = (8'sh80 >> r3[6:0]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
