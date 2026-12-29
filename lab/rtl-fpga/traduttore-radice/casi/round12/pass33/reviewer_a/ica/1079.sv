module t(input clk, input [3:0] i0, input [7:0] i1, input signed [199:0] i2, input [39:0] i3, input [31:0] i4, output [7:0] o0, output [39:0] o1, output [199:0] o2, output signed [199:0] o3, output [3:0] o4, output logic [199:0] c0, output [39:0] qr0, output [39:0] qr1, output [31:0] qr2, output [3:0] qr3);
  logic [39:0] r0;
  logic [39:0] r1;
  logic signed [31:0] r2;
  logic [3:0] r3;
  function automatic [3:0] f0(input signed [3:0] x, input [31:0] y); f0 = $unsigned(y[12:0]); if ((x[2:2] - x[y[0:0] +: 3])) f0 = f0 ^ {y, x, y}; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (x == y); endfunction
  function automatic [3:0] f1(input [39:0] x, input signed [39:0] y); f1 = y; endfunction
  assign o0 = ($signed(4'(i1)) || (~40'(40'shffffffffff)));
  wire [3:0] w0 = $unsigned((i3 ? r2 : i3[17:14]));
  assign o1 = (((-40'h0) || (4'sh1 ? i3 : i2)) == (~(i0 ^ 4'h6)));
  wire signed [31:0] w1 = {(i4[12:1] >>> 64), {3{i2}}, (r0[34] + r3[2:0])};
  assign o2 = i1[0:0];
  assign o3 = $countones((signed'(i4) ~^ (-r0[13])));
  assign o4 = $signed(signed'((r0 % 5)));
  wire signed [7:0] w4 = (i3 || (|(r2)));
  always_ff @(posedge clk) begin
    r0 <= (((-8'sh0) ? (i0[3:0] | i3) : $signed(r3)) ? (signed'(w1) ? i0 : (-i3)) : ((r3[2] ? i1 : i4) / 5));
    r1 <= (~((~64'had85bd745ccecd40) << 1));
    r2 <= $signed((signed'(w1) + (r1 ? i2 : w0)));
    case (w4[2:0]) 0: r3 <= {4{(r3[i3[1:0] +: 1] + w0)}}; 1, 2: r3 <= {1{(i4 * r0)}}; 3'h1: r3 <= $signed(i0); default: r3 <= (~|(w4[w4[1:0] +: 4])); endcase
  end
  always_comb begin logic [199:0] v; v = 8'h13; for (int k=0;k<2;k++) if (40'(r0)) v = v + (8'shc5 % 5); else v[179] = (w4 || w1); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
