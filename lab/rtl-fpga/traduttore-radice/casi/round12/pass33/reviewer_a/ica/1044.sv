module t(input clk, input [32:0] i0, input [63:0] i1, input [64:0] i2, input [15:0] i3, input [15:0] i4, output signed [64:0] o0, output signed [6:0] o1, output [15:0] o2, output [15:0] o3, output [6:0] o4, output logic [32:0] c0, output [63:0] qr0, output [6:0] qr1, output [32:0] qr2, output [64:0] qr3);
  logic [63:0] r0;
  logic [6:0] r1;
  logic [32:0] r2;
  logic signed [64:0] r3;
  function automatic signed [32:0] f0(input [63:0] x, input [15:0] y); f0 = (x << y[3:0]); if ({2{y}}) f0 = f0 ^ x; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (x[4:4] << x[4:0]); endfunction
  function automatic [64:0] f1(input [64:0] x, input [32:0] y); f1 = (7'h2d % 5); if (x[x[4:0] +: 7]) f1 = f1 ^ 16'(y); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (y[32:0] * x[34:3]); endfunction
  assign o0 = (((i1 / 5) <<< i1[4:0]) - ($unsigned(r1) ^ (~|(r2))));
  assign o1 = (^(((&(i2)) >> r0[3:0])));
  assign o2 = (~|(i3));
  wire [15:0] w2 = (i1[45] & (64'h1 * i0));
  assign o3 = $countones((~(r3[57:37] ^ i2)));
  assign o4 = (((r2 << i1[3:0]) >> i3[4:0]) > (!((w2 >>> 3))));
  always_ff @(posedge clk) begin
    if ({3{64'h7ab5bc7284687179}}) r0 <= r1; else r0 <= f0(r0[r1[4:0] +: 19], i1);
    if ($signed(r1)) r1 <= {(i0 - i4)}; else r1 <= $signed(i3);
    case (i3[2:0]) 0: r2 <= ({r0, i3} - $signed(r1)); 1, 2: r2 <= ((~r2) - (~i3)); 3'sh0: r2 <= $signed(r2[i2[2:0] +: 19]); default: r2 <= 64'(r3[11]); endcase
    case (w2[3:0]) 0: r3 <= (i2 == (i4[7:4] ? r0 : r1)); 1, 2: r3 <= 65'($signed(r0)); 3'h0: r3 <= 64'sh1; default: r3 <= r2; endcase
  end
  always_comb begin logic [32:0] v; v = i1; for (int k=0;k<3;k++) if ({2{i2}}) v = v + (~v); else v[31] = (i4 ? r3 : i4); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
