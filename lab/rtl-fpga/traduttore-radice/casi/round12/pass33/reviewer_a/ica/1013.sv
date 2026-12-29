module t(input clk, input [31:0] i0, input [7:0] i1, input signed [3:0] i2, input signed [3:0] i3, input signed [31:0] i4, output [39:0] o0, output [3:0] o1, output [199:0] o2, output [31:0] o3, output signed [39:0] o4, output logic [7:0] c0, output [31:0] qr0, output [39:0] qr1, output [3:0] qr2, output [31:0] qr3);
  logic signed [31:0] r0;
  logic [39:0] r1;
  logic signed [3:0] r2;
  logic [31:0] r3;
  function automatic [7:0] f0(input signed [7:0] x, input signed [31:0] y); f0 = ((x[x[1:0] +: 4] < y) | (y | y[20])); endfunction
  function automatic signed [199:0] f1(input signed [3:0] x, input signed [39:0] y); f1 = $signed((x[y[1:0] +: 1] ~^ x[3])); endfunction
  assign o0 = (($unsigned(i3[3]) ~^ r1) ~^ i0);
  assign o1 = $countones(f1((i4[15:1] ? i1 : r0[26:18]), (i0 + r0)));
  assign o2 = r1[19];
  assign o3 = (-(-(r0 & r0)));
  assign o4 = i4;
  always_ff @(posedge clk) begin
    if ($signed(i0)) r0 <= i4; else r0 <= $unsigned(i0[8:0]);
    if ((i3 >= r0)) r1 <= {2{40'(r0[10])}}; else r1 <= $unsigned(r1[10:0]);
    if ({1{64'sh0}}) r2 <= ((r1 ^ i3) ~^ (~r2[3])); else r2 <= {8'shff, i1, r2};
    r3 <= $unsigned(i4[13:3]); r3[r2[3:0] +: 6] <= (8'(r2[i2[1:0] +: 1]) << r1[2:0]);
  end
  always_comb begin logic [7:0] v; v = (r1[1:0] / 4); for (int k=0;k<5;k++) if ((r0[4:3] << 32)) v = v + (r2 ^ r2); else v[3] = (~i4[20]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
