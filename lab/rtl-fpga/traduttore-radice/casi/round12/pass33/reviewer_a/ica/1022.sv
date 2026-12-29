module t(input clk, input [63:0] i0, input signed [32:0] i1, input [63:0] i2, input [6:0] i3, input signed [32:0] i4, output [32:0] o0, output signed [6:0] o1, output [15:0] o2, output signed [63:0] o3, output [6:0] o4, output logic [63:0] c0, output [6:0] qr0, output [63:0] qr1, output [63:0] qr2, output [15:0] qr3);
  logic [6:0] r0;
  logic [63:0] r1;
  logic signed [63:0] r2;
  logic signed [15:0] r3;
  function automatic [15:0] f0(input [63:0] x, input [15:0] y); f0 = $unsigned(signed'(y)); endfunction
  function automatic [64:0] f1(input [6:0] x, input [15:0] y); f1 = (64'hee725f92bcf645fd <= y); if ((x / 3)) f1 = f1 ^ (64'h0 << x[6:0]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (y[y[1:0] +: 10] >>> x[6:0]); endfunction
  assign o0 = ((64'h0 == {i4[30:18]}) & ($unsigned(i1) ? $unsigned(33'sh6b8f8ce8) : (&(i0[6]))));
  wire [15:0] w0 = signed'(7'(i2));
  assign o1 = ((-i4) << i0[6:0]);
  assign o2 = i0;
  assign o3 = ($unsigned((-i2[33:12])) > {w0[3:0], i1});
  wire [63:0] w3 = (f0(w0, 33'h1) >>> 7);
  assign o4 = ($countones((-7'h40)) - ((r1[48:0] || w0) ? signed'(w0) : i2));
  wire [32:0] w4 = {(i0 << i3[4:0])};
  always_ff @(posedge clk) begin
    if ((-w3[23])) r0 <= (&((r1 < i2))); else r0 <= (64'h1 | i2);
    case (i4[4:0]) 0: r1 <= $signed({3{i0}}); 1, 2: r1 <= (&((w4 ~^ r3[1:0]))); 3'sh7: r1 <= (i4 >> i1[3:0]); default: r1 <= i2[48:1]; endcase
    r2 <= (i1 | i3); r2[i3[1:0] +: 59] <= ((w0 && 16'hd292) >= (r1 ? w4[28:0] : r2[44]));
    r3 <= (~{(r0[0:0] >>> 64), (r0[1:1] >>> 33)});
  end
  always_comb begin logic [63:0] v; v = ((r3[r3[1:0] +: 13] & w3) ? (w0 >> 33) : (-r2)); for (int k=0;k<2;k++) if ({i3, r2, w0}) v = v + (&(w0[13:0])); else v[9] = i1[w3[4:0] +: 2]; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
