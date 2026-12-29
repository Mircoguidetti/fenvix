module t(input clk, input signed [7:0] i0, input [12:0] i1, input signed [2:0] i2, input signed [2:0] i3, input signed [0:0] i4, output [12:0] o0, output signed [0:0] o1, output signed [12:0] o2, output [31:0] o3, output signed [0:0] o4, output logic [2:0] c0, output [31:0] qr0, output [31:0] qr1, output [31:0] qr2, output [0:0] qr3);
  logic [31:0] r0;
  logic signed [31:0] r1;
  logic [31:0] r2;
  logic signed [0:0] r3;
  function automatic [7:0] f0(input signed [0:0] x, input [31:0] y); f0 = {x}; endfunction
  function automatic signed [12:0] f1(input [0:0] x, input signed [31:0] y); f1 = {(y ? 32'sh1 : y)}; endfunction
  assign o0 = (((i3 % 5) / 5) + $signed(i1));
  wire [2:0] w0 = r3;
  assign o1 = {(signed'(r1) >>> r0[6:0]), 8'(signed'(i4))};
  assign o2 = (((r1 ? r2 : i1) && (i4 > 13'sh1fff)) == ($countones(1'sh0) >> i0[3:0]));
  assign o3 = (f1((r0 ~^ r2), 8'(i0)) % 3);
  assign o4 = ($countones((i2 ^ i0)) << 31);
  always_ff @(posedge clk) begin
    if (3'(w0)) r0 <= 1'(32'(i2)); else r0 <= {3{i1}};
    r1 <= {1{r2}}; r1[i0[3:0] +: 10] <= i4;
    if ((i3 >> i2)) r2 <= i1[10]; else r2 <= {w0};
    r3 <= $unsigned(i2[0:0]); r3[0 +: 1] <= ((i0 ? i0 : i2) & (i4 ? i1[i3[2:0] +: 5] : i1));
  end
  always_comb begin logic [2:0] v; v = ((!(r0)) / 3); for (int k=0;k<3;k++) if ((~8'h80)) v = v + i0[3:1]; else v[1] = {r2[30:24], i3, i4}; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
