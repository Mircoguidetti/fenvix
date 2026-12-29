module t(input clk, input signed [127:0] i0, input [0:0] i1, input signed [94:0] i2, input signed [0:0] i3, input [0:0] i4, output [0:0] o0, output [30:0] o1, output [129:0] o2, output [30:0] o3, output signed [0:0] o4, output logic [127:0] c0, output [94:0] qr0, output [127:0] qr1, output [0:0] qr2, output [30:0] qr3);
  logic signed [94:0] r0;
  logic [127:0] r1;
  logic [0:0] r2;
  logic [30:0] r3;
  function automatic [94:0] f0(input signed [0:0] x, input signed [129:0] y); f0 = y; if ($signed(x)) f0 = f0 ^ (x ? y : x); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + $countones(64'h8000000000000000); endfunction
  function automatic signed [129:0] f1(input [63:0] x, input [63:0] y); f1 = y; endfunction
  assign o0 = ({$signed(r3[20:0]), (r2 ? i4 : r0[i3 +: 8])} >>> r2);
  assign o1 = (-$unsigned({r3[21:0]}));
  assign o2 = (~((i3 <<< r2) + (1'h1 << 7)));
  assign o3 = ({(r2 == i4)} * 64'sh0);
  assign o4 = {2{((i1 && r3) >>> 3)}};
  wire signed [129:0] w4 = {$signed(i4), f1(r2, r2), 95'(r2)};
  always_ff @(posedge clk) begin
    r0 <= {3{i1}}; r0[i2[4:0] +: 53] <= {2{i3}};
    case (r0[3:0]) 0: r1 <= ((r3 ~^ i2) | $unsigned(r3)); 1, 2: r1 <= (r3[23:20] % 10); 3'sh7: r1 <= (i2 + 64'hbfbd2ca005ff1e1f); default: r1 <= (~i0); endcase
    r2 <= (f1((i1 == i2), (r3[12:1] < r2)) >> 1);
    case (r0[3:0]) 0: r3 <= (~(i4 - w4)); 1, 2: r3 <= ((64'shdcdd4acda7515149 | r3[r3[3:0] +: 3]) ? (i4 ^ 64'shffffffffffffffff) : (w4[79] & i1)); 3'h7: r3 <= f1(64'hca57b43b0777f50d, r2); default: r3 <= (r1[23] - i1); endcase
  end
  always_comb begin logic [127:0] v; v = $countones($unsigned(w4[118])); for (int k=0;k<4;k++) if ($signed(r0)) v = v + (~31'h36e7c6aa); else v[103] = (~|(i3)); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
