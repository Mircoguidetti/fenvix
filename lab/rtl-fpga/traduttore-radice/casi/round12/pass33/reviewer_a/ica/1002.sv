module t(input clk, input signed [7:0] i0, input [31:0] i1, input [199:0] i2, input [39:0] i3, input signed [7:0] i4, output [31:0] o0, output signed [3:0] o1, output [39:0] o2, output [3:0] o3, output [39:0] o4, output logic [199:0] c0, output [3:0] qr0, output [199:0] qr1, output [7:0] qr2, output [7:0] qr3);
  logic [3:0] r0;
  logic [199:0] r1;
  logic [7:0] r2;
  logic signed [7:0] r3;
  function automatic signed [39:0] f0(input signed [31:0] x, input [199:0] y); f0 = (4'h8 ^ y[126]); if ((40'hffffffffff + x)) f0 = f0 ^ (8'sh0 & y); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (x >> x[2:0]); endfunction
  function automatic [3:0] f1(input signed [31:0] x, input signed [199:0] y); f1 = (4'hd < y); endfunction
  assign o0 = (~^(((r1 & 32'hffffffff) >> 32)));
  wire [31:0] w0 = ($signed(i3) ^ (i4[2:0] * 32'h0));
  assign o1 = {($unsigned(r2) ? $unsigned(r3) : (~w0[14:6])), ((i2 << r3[4:0]) > (r1[0:0] * r2[3:0]))};
  wire [3:0] w1 = $countones((-i4[r1[2:0] +: 1]));
  assign o2 = ($signed((-i2[153:0])) / 3);
  wire [3:0] w2 = ((64'h1 ? i2 : r1) ^ i0[5]);
  assign o3 = (((r0 ~^ r1) + (i0[r2[1:0] +: 4] ^ w0[i4[2:0] +: 19])) ^ ((i0 + 32'hd8837020) >> 33));
  assign o4 = (~i1);
  wire signed [39:0] w4 = ((i3[i0[3:0] +: 14] & i1) / 5);
  always_ff @(posedge clk) begin
    r0 <= (r0 & 4'h8); r0[r1[0:0] +: 3] <= ((i3 ? r1[52:0] : r3[2:2]) << 31);
    r1 <= (~r1); r1[w0[6:0] +: 35] <= (|(i2[167]));
    r2 <= (-r0); r2[i1[2:0] +: 1] <= i2;
    r3 <= ($unsigned(200'(r0)) & $signed((i2[14:0] >> 7)));
  end
  always_comb begin logic [199:0] v; v = (signed'(w1[w1[1:0] +: 1]) % 5); for (int k=0;k<2;k++) if ((-r0)) v = v + (~w4); else v[72] = $unsigned(i4); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
