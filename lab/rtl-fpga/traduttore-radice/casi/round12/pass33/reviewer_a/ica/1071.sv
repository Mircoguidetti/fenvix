module t(input clk, input [12:0] i0, input signed [31:0] i1, input [0:0] i2, input signed [2:0] i3, input [31:0] i4, output [0:0] o0, output [7:0] o1, output [12:0] o2, output signed [7:0] o3, output [12:0] o4, output logic [2:0] c0, output [7:0] qr0, output [31:0] qr1, output [0:0] qr2, output [7:0] qr3);
  logic signed [7:0] r0;
  logic [31:0] r1;
  logic signed [0:0] r2;
  logic [7:0] r3;
  function automatic [7:0] f0(input [31:0] x, input signed [7:0] y); f0 = ((x >>> y[4:0]) >>> y[4:0]); endfunction
  function automatic signed [31:0] f1(input [31:0] x, input [0:0] y); f1 = x; if (13'sh1000) f1 = f1 ^ (3'h1 * x[y +: 16]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (&(y)); endfunction
  assign o0 = (((r2 ^ i1) && (i2 % 7)) ^ (f0(i4, r2) * (r3 & r2)));
  assign o1 = f1({(3'h0 <= i2), (~r1)}, ({r2, i4[23:0]} ~^ (i3[i2 +: 1] > i4[i1[3:0] +: 9])));
  wire signed [2:0] w1 = {2{(i2 && r1)}};
  assign o2 = ((-i2) ? {1{$unsigned(i2)}} : {i3[2], f0(i3, 3'h7)});
  assign o3 = signed'(f0(f0(r1, i3), (r0 >> 32)));
  wire [2:0] w3 = ((8'ha7 > r2) << 3);
  assign o4 = r3;
  always_ff @(posedge clk) begin
    case (w3) 0: r0 <= ((8'hff ~^ w1[r1[0:0] +: 2]) < $unsigned(i4)); 1, 2: r0 <= ((r1 << 31) && f0(w1, i4)); 3'h0: r0 <= (i3[0] ? 32'h1 : i0); default: r0 <= {r2, r2}; endcase
    if ($unsigned(i1[24:22])) r1 <= (~(i0 <= i1)); else r1 <= 32'(w1);
    r2 <= ((r2 ^ (w3[2:0] * i3)) + f1(r2, 13'(i3[0:0])));
    r3 <= (~$unsigned((r0 + r1)));
  end
  always_comb begin logic [2:0] v; v = ({2{1'sh1}} | {r0, r0, 1'sh1}); for (int k=0;k<3;k++) if ($unsigned(r0)) v = v + 3'(32'hffffffff); else v[1] = (i0 * w3); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
