module t(input clk, input signed [0:0] i0, input signed [0:0] i1, input signed [127:0] i2, input [0:0] i3, input [127:0] i4, output signed [0:0] o0, output [0:0] o1, output [63:0] o2, output signed [0:0] o3, output [129:0] o4, output logic [30:0] c0, output [63:0] qr0, output [127:0] qr1, output [0:0] qr2, output [63:0] qr3);
  logic [63:0] r0;
  logic signed [127:0] r1;
  logic signed [0:0] r2;
  logic signed [63:0] r3;
  function automatic signed [63:0] f0(input [63:0] x, input signed [129:0] y); f0 = (64'h8000000000000000 & y); if ((y * y)) f0 = f0 ^ $unsigned(64'h0); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (1'h1 - x); endfunction
  function automatic signed [0:0] f1(input [94:0] x, input signed [0:0] y); f1 = ((x ^ 64'sh8000000000000000) < $unsigned(x[21:2])); endfunction
  assign o0 = (((r3 & 64'sh88ff254607a9b352) <= {r1[1:1], i4[120:0]}) - (f0(r2, 31'sh1) >> 3));
  assign o1 = ({(i3 >>> r2)} | (~|((-i1))));
  assign o2 = (!(((i0 ~^ r1) ~^ (r3 | r0))));
  wire [63:0] w2 = (-64'sh33b8011af2cd3010);
  assign o3 = i0;
  assign o4 = ((i1 != (r3 == r3)) <<< r0[2:0]);
  always_ff @(posedge clk) begin
    if ($signed(i1)) r0 <= (i1 + $countones(r1)); else r0 <= (r1 / 10);
    if ((w2 ? w2[i2[4:0] +: 14] : i1)) r1 <= $unsigned((i2[77:60] >= 64'h0)); else r1 <= (-64'h1);
    case (w2[4:0]) 0: r2 <= (f1(i3, i3) >>> 1); 1, 2: r2 <= (r1 ~^ (i2 && r0[31:0])); 3'sh5: r2 <= (r0 % 5); default: r2 <= (-i2); endcase
    r3 <= r1;
  end
  always_comb begin logic [30:0] v; v = {(i2 - r3[r2 +: 40]), signed'(w2[57:0])}; for (int k=0;k<5;k++) if (r3[46]) v = v + i1; else v[13] = (!(r1)); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
