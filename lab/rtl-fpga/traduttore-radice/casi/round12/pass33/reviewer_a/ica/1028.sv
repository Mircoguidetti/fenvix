module t(input clk, input signed [199:0] i0, input [31:0] i1, input [7:0] i2, input signed [199:0] i3, input signed [7:0] i4, output signed [3:0] o0, output [199:0] o1, output [7:0] o2, output signed [199:0] o3, output signed [199:0] o4, output logic [3:0] c0, output [3:0] qr0, output [3:0] qr1, output [7:0] qr2, output [3:0] qr3);
  logic [3:0] r0;
  logic [3:0] r1;
  logic [7:0] r2;
  logic [3:0] r3;
  function automatic [31:0] f0(input [31:0] x, input [3:0] y); f0 = (-32'h80000000); if ($unsigned(y[0])) f0 = f0 ^ (x | x); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + y[2]; endfunction
  function automatic [3:0] f1(input signed [7:0] x, input [7:0] y); f1 = {2{(40'sh0 >= x[7])}}; endfunction
  assign o0 = {((i3 * i2) - (r2 << 7)), f0(i4, (8'h56 ^ i3)), r2};
  wire [3:0] w0 = ((r0 && i3[i1[6:0] +: 11]) * (-4'h0));
  assign o1 = (i1[6:0] ^ ((~r3) > (w0[i4[0:0] +: 3] | r2)));
  assign o2 = i1[7:1];
  wire [3:0] w2 = (i2 == (i0 + i4));
  assign o3 = ((r1[3] ^ (w2[1] << 32)) - 200'(32'(i2)));
  assign o4 = signed'($countones(f0(i1[10:0], i1)));
  always_ff @(posedge clk) begin
    r0 <= {i4}; r0[0 +: 4] <= r0;
    if (signed'(i4)) r1 <= ((r2[3:3] << 33) / 3); else r1 <= (i3 || 4'h0);
    if ((r3[3] ? w0 : r1)) r2 <= ({1{i0[161:0]}} ^ (w2[0:0] + i0[136])); else r2 <= $unsigned(r1[w0[1:0] +: 1]);
    r3 <= ((32'(i3) != (i1 % 3)) & f1(i0[i3[6:0] +: 14], (r3 ? r0[0] : i0)));
  end
  always_comb begin logic [3:0] v; v = ((r0 ? r0 : w0) != (r0[i1[1:0] +: 1] > w0)); for (int k=0;k<4;k++) if (w0) v = v + (~^(4'sh8)); else v[0] = i2[0:0]; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
