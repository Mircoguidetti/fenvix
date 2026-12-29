module t(input clk, input signed [7:0] i0, input [2:0] i1, input [31:0] i2, input [2:0] i3, input [7:0] i4, output [0:0] o0, output [7:0] o1, output signed [2:0] o2, output signed [0:0] o3, output [0:0] o4, output logic [31:0] c0, output [12:0] qr0, output [2:0] qr1, output [7:0] qr2, output [2:0] qr3);
  logic signed [12:0] r0;
  logic signed [2:0] r1;
  logic [7:0] r2;
  logic [2:0] r3;
  function automatic [0:0] f0(input [7:0] x, input signed [12:0] y); f0 = ((y[11:0] % 4) <<< y[2:0]); endfunction
  function automatic [12:0] f1(input signed [7:0] x, input signed [12:0] y); f1 = ((-y) >> x[6:0]); endfunction
  assign o0 = (r1 < (~^((r2 && i4[7:0]))));
  wire [12:0] w0 = ($unsigned(i0) ? (i1[r0[0:0] +: 1] ~^ r0) : (i3 < 1'h0));
  assign o1 = $signed((f1(w0, r2) << w0[3:0]));
  wire [0:0] w1 = (f1(i4, r0) << 7);
  assign o2 = f1(((i0 * r1) % 7), (i0[7] != (1'h0 * 32'shc062a3ec)));
  wire signed [12:0] w2 = ((i2 - 8'sh80) << 7);
  assign o3 = ((!(f1(w1, r0))) / 7);
  wire [0:0] w3 = {(-w1), (i3[2:0] ^ r1)};
  assign o4 = (&(((i4[i2[0:0] +: 7] != w3) + (!(w2[12])))));
  always_ff @(posedge clk) begin
    if (i2) r0 <= (f0(w2, 8'h43) - $countones(w0[6])); else r0 <= (w3 | r3);
    r1 <= (((w2 ^ r2) - i0) == (~32'ha80eaf9e));
    r2 <= $countones(i1);
    if ((r2 >> i0[3:0])) r3 <= ((w3 << 33) - 32'hffffffff); else r3 <= $signed(i4[4:3]);
  end
  always_comb begin logic [31:0] v; v = (~&((r1 && 32'hffffffff))); for (int k=0;k<3;k++) if ((i0 * i2[29:28])) v = v + f1(32'hffffffff, r1); else v[10] = {3{w0[10]}}; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
