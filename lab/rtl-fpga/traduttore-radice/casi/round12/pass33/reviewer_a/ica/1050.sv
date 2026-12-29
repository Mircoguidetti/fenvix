module t(input clk, input [127:0] i0, input [63:0] i1, input [0:0] i2, input [30:0] i3, input [0:0] i4, output signed [63:0] o0, output signed [129:0] o1, output [94:0] o2, output [30:0] o3, output [94:0] o4, output logic [127:0] c0, output [94:0] qr0, output [63:0] qr1, output [0:0] qr2, output [129:0] qr3);
  logic [94:0] r0;
  logic [63:0] r1;
  logic [0:0] r2;
  logic [129:0] r3;
  function automatic signed [63:0] f0(input signed [94:0] x, input [94:0] y); f0 = ((y != y) >> y[4:0]); endfunction
  function automatic [0:0] f1(input signed [127:0] x, input [63:0] y); f1 = 130'((x > y)); endfunction
  assign o0 = (((~i3) + i2) ? 128'((i2 << i1[2:0])) : i0);
  assign o1 = (((r3 - i3) ^ (i2 ~^ r1)) / 5);
  wire [30:0] w1 = (|(i3));
  assign o2 = (~$countones((i4 <<< i3[2:0])));
  assign o3 = w1;
  assign o4 = {1{((r2 ? w1[30] : i3[1]) % 10)}};
  always_ff @(posedge clk) begin
    r0 <= (({64'h0, 1'sh1} <<< r3[2:0]) ~^ ((64'h0 ? r0 : 1'h1) ? (31'h1 | i2) : w1));
    if ((i1[14] | i1)) r1 <= r1[i3[4:0] +: 32]; else r1 <= (i1[2:2] * r1);
    r2 <= {2{r1[r1[3:0] +: 35]}};
    r3 <= ({64'hffffffffffffffff, $signed(i4), (-r2)} ~^ $unsigned((i0[52:0] ? i3 : i4)));
  end
  always_comb begin logic [127:0] v; v = ($unsigned(i0) + (r2 != r2)); for (int k=0;k<2;k++) if ((i2 & w1)) v = v + {4{i0[r0[5:0] +: 8]}}; else v[75] = $countones(64'hb1cc3c91eb954e7f); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
