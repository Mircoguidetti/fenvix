module t(input clk, input [7:0] i0, input signed [3:0] i1, input signed [3:0] i2, input [3:0] i3, input [199:0] i4, output signed [39:0] o0, output signed [7:0] o1, output [199:0] o2, output [39:0] o3, output signed [31:0] o4, output logic [39:0] c0, output [7:0] qr0, output [39:0] qr1, output [3:0] qr2, output [199:0] qr3);
  logic [7:0] r0;
  logic [39:0] r1;
  logic [3:0] r2;
  logic signed [199:0] r3;
  function automatic [199:0] f0(input [199:0] x, input [7:0] y); f0 = $unsigned(x[99:0]); if ({2{x}}) f0 = f0 ^ y; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + x; endfunction
  function automatic [31:0] f1(input [7:0] x, input [31:0] y); f1 = (x >> 32); if ((y & x[1:0])) f1 = f1 ^ (x >>> 7); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (y || y[y[3:0] +: 12]); endfunction
  assign o0 = (f1((i2 <= r0), (r2 > r1)) == ((i3 || r3) - $countones(i4)));
  assign o1 = i2;
  assign o2 = i3;
  assign o3 = ((~i2[0:0]) || ({4{r1}} ? $unsigned(r2) : (i2 % 7)));
  assign o4 = ((32'hffffffff << i2) | r2);
  always_ff @(posedge clk) begin
    if ($unsigned(i0[i4[0:0] +: 7])) r0 <= ((r1[r0[3:0] +: 16] != i2) | (i3 * i3[3:0])); else r0 <= (r1[36:21] != 32'he3fbf674);
    r1 <= (i0[3] <= i2); r1[i0[4:0] +: 9] <= (r0[5:1] <<< r2);
    case (i0[2:0]) 0: r2 <= ({r1[24:23]} << 32); 1, 2: r2 <= (-(r1 ? 64'sh497b06b9ecda3e2b : i1)); 3'h7: r2 <= r1[7]; default: r2 <= (r0 < r1[6]); endcase
    case (i4[3:0]) 0: r3 <= ((8'h64 | i1[i3[1:0] +: 1]) | {i1}); 1, 2: r3 <= {(i2 ~^ i2), $signed(i4), r0}; 3'h5: r3 <= (i0 & i0); default: r3 <= {i1, i1[3:0], r3}; endcase
  end
  always_comb begin logic [39:0] v; v = ({3{40'sh0}} <<< r2); for (int k=0;k<2;k++) if ((i2 ~^ i2[i3[0:0] +: 2])) v = v + (i2 << 33); else v[2] = (r2 ^ r1[23:0]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
