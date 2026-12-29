module t(input clk, input [39:0] i0, input [7:0] i1, input [3:0] i2, input signed [39:0] i3, input signed [31:0] i4, output signed [31:0] o0, output [39:0] o1, output signed [31:0] o2, output [199:0] o3, output [31:0] o4, output logic [39:0] c0, output [39:0] qr0, output [199:0] qr1, output [3:0] qr2, output [7:0] qr3);
  logic signed [39:0] r0;
  logic signed [199:0] r1;
  logic [3:0] r2;
  logic signed [7:0] r3;
  function automatic signed [39:0] f0(input signed [7:0] x, input signed [31:0] y); f0 = (~x); if (y) f0 = f0 ^ {4{y[14:13]}}; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + signed'(y[25:0]); endfunction
  function automatic [199:0] f1(input [31:0] x, input [39:0] y); f1 = $unsigned((x >>> y[6:0])); endfunction
  assign o0 = ((4'he + 64'shbf24d466a3e5e65) - $signed((-32'sh1)));
  assign o1 = (((r0 ? i0 : i1) ? 32'(i2) : {4{i2}}) || {(r2 | i2)});
  assign o2 = 32'(((r3[1:0] * r0[17]) && (r3 == i2)));
  wire [199:0] w2 = ((i4[13:6] & i4) != (i2[3:2] >> r1[2:0]));
  assign o3 = {1{(4'sh9 ^ $signed(i1[1:0]))}};
  wire [39:0] w3 = signed'((^(4'sh1)));
  assign o4 = (~((w3[16:11] * r2) && {32'shbfd9262d, i1}));
  wire signed [3:0] w4 = {(r1 | r1), (i3 % 3), f0(i4, w3)};
  always_ff @(posedge clk) begin
    case (i2) 0: r0 <= (-(r3[1:0] ? i0[32] : r3)); 1, 2: r0 <= r3; 3'sh1: r0 <= (w2[r2[3:0] +: 21] && r1); default: r0 <= (|(i1)); endcase
    if ((32'h1 ~^ i1[3])) r1 <= {(r3[4] - r2)}; else r1 <= f0(r2[1:1], i3);
    case (r1[3:0]) 0: r2 <= 32'((r2 - i4[w3[3:0] +: 2])); 1, 2: r2 <= ((r0[34] + r3) & (r2[1:0] ^ 32'h80000000)); 3'h0: r2 <= (8'hb4 + r1[172:0]); default: r2 <= {i0[37:0]}; endcase
    if ((4'h8 << i0[6:0])) r3 <= ((i4 >= w4) | i3); else r3 <= w4;
  end
  always_comb begin logic [39:0] v; v = w3; for (int k=0;k<2;k++) if ((i2[2] & w4)) v = v + (r2[3:2] <= i0); else v[27] = (i0 / 4); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
