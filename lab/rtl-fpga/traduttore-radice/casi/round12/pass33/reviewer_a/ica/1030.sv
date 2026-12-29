module t(input clk, input [12:0] i0, input [2:0] i1, input [2:0] i2, input [12:0] i3, input [31:0] i4, output [31:0] o0, output [12:0] o1, output [12:0] o2, output signed [31:0] o3, output [2:0] o4, output logic [31:0] c0, output [12:0] qr0, output [12:0] qr1, output [2:0] qr2, output [31:0] qr3);
  logic [12:0] r0;
  logic [12:0] r1;
  logic signed [2:0] r2;
  logic signed [31:0] r3;
  function automatic [7:0] f0(input [0:0] x, input [7:0] y); f0 = ((x == x) | (~&(x))); endfunction
  function automatic [2:0] f1(input [0:0] x, input [2:0] y); f1 = (y[1:0] & y); if ((y && x)) f1 = f1 ^ {y}; for (int k=0;k<3;k++) f1 = {f1, 1'b0} + $unsigned(32'h80000000); endfunction
  assign o0 = i3;
  wire signed [0:0] w0 = (signed'(r2) ^ (r0 | 3'h1));
  assign o1 = $countones((r0 >>> 3));
  assign o2 = (3'sh4 >>> w0);
  assign o3 = ((~i2) + $signed((i3 >= r0[r0[2:0] +: 2])));
  assign o4 = {({3'h4, r1, 32'sh6c520e27} < (1'h0 <= i0)), ((~|(13'sh185c)) + (r2 | i2))};
  always_ff @(posedge clk) begin
    if ((-i2[2:0])) r0 <= {{2{i2}}, (~r0[4:0]), (i4 & w0)}; else r0 <= (i0[8:7] ~^ i2);
    r1 <= (((!(i4)) || f0(1'h1, i4[1])) != (~&(8'(w0))));
    r2 <= (r2[0:0] % 5);
    r3 <= (((r3 || r0) ~^ (w0 % 5)) - ((13'h1fff ~^ i2) - i2));
  end
  always_comb begin logic [31:0] v; v = {3{(i3 << 31)}}; for (int k=0;k<2;k++) if ((~^(i4))) v = v + {1'h1, r0}; else v[23] = i2; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
