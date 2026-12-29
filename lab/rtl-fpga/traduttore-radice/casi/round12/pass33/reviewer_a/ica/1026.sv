module t(input clk, input signed [12:0] i0, input signed [7:0] i1, input [12:0] i2, input signed [31:0] i3, input [31:0] i4, output [7:0] o0, output signed [31:0] o1, output signed [0:0] o2, output signed [0:0] o3, output signed [7:0] o4, output logic [12:0] c0, output [0:0] qr0, output [7:0] qr1, output [2:0] qr2, output [7:0] qr3);
  logic signed [0:0] r0;
  logic signed [7:0] r1;
  logic [2:0] r2;
  logic signed [7:0] r3;
  function automatic signed [31:0] f0(input [0:0] x, input signed [31:0] y); f0 = ({2{y}} * (x == y[17:12])); endfunction
  function automatic [0:0] f1(input signed [31:0] x, input signed [0:0] y); f1 = (~^(1'h1)); if ({3'sh0, 32'sh920b90c9}) f1 = f1 ^ signed'(y); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (x[26] ~^ y); endfunction
  assign o0 = r1[7:0];
  wire signed [7:0] w0 = (32'(r0) * (i3[10] ~^ r0));
  assign o1 = (r3 <= 32'((-i1)));
  assign o2 = {1{13'(r0)}};
  assign o3 = $signed(w0[5]);
  assign o4 = (((r0 / 3) - {2{32'sh80000000}}) >>> 7);
  wire signed [7:0] w4 = ((1'sh1 - r0) - (i4[10] & 13'h5b8));
  always_ff @(posedge clk) begin
    r0 <= {3{(w4 ? $unsigned(r2) : (r1 ? w4 : i2))}};
    r1 <= i1; r1[r3[1:0] +: 3] <= ((13'sh0 == i0) * {r3[r3[1:0] +: 3]});
    case (i2[6:0]) 0: r2 <= $signed(f1(i1, r1)); 1, 2: r2 <= 32'((i3[4:1] ~^ i3)); 3'sh5: r2 <= $unsigned(r0); default: r2 <= 1'(i0[9:0]); endcase
    if ((r2[2:1] ? i3 : i3)) r3 <= {(1'h1 | i2)}; else r3 <= 32'(8'she2);
  end
  always_comb begin logic [12:0] v; v = (i1 ? (r3 | i0) : (i3 * r0)); for (int k=0;k<3;k++) if ((3'h0 + r2[i4[0:0] +: 1])) v = v + f1(i3[0:0], w4); else v[2] = (3'h1 % 4); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
