module t(input clk, input signed [6:0] i0, input [63:0] i1, input signed [32:0] i2, input signed [64:0] i3, input [63:0] i4, output signed [32:0] o0, output signed [64:0] o1, output [63:0] o2, output [32:0] o3, output signed [15:0] o4, output logic [15:0] c0, output [15:0] qr0, output [63:0] qr1, output [15:0] qr2, output [32:0] qr3);
  logic signed [15:0] r0;
  logic [63:0] r1;
  logic signed [15:0] r2;
  logic signed [32:0] r3;
  function automatic signed [63:0] f0(input [6:0] x, input [63:0] y); f0 = 7'(64'h0); if ((y & 7'h19)) f0 = f0 ^ $unsigned(64'h352c5edc45c5a775); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (x ? x : y); endfunction
  function automatic [32:0] f1(input [32:0] x, input [63:0] y); f1 = ((x[3:1] - x) <<< x[2:0]); endfunction
  assign o0 = 7'h1;
  assign o1 = (r1 / 5);
  assign o2 = ($unsigned(i2[21:0]) || r0);
  assign o3 = {1{((i4 ~^ r2[i2[1:0] +: 12]) ? (-i1[50:0]) : (i1[49:11] ~^ i4[32:0]))}};
  wire signed [63:0] w3 = $unsigned((-i2));
  assign o4 = (((7'sh0 * i0[2]) >> r1[4:0]) - ((7'sh1 <= i2) || (i4 ~^ w3[r0[4:0] +: 25])));
  always_ff @(posedge clk) begin
    r0 <= ($countones({2{7'h2c}}) | (~i3[53:0]));
    r1 <= i4[r1[3:0] +: 34]; r1[0 +: 64] <= i1;
    if ((&(r1))) r2 <= i0; else r2 <= (16'ha874 + w3[r3[3:0] +: 34]);
    r3 <= f0(r2, 64'h8000000000000000); r3[r0[3:0] +: 11] <= 16'((r3 ? r0 : i4));
  end
  always_comb begin logic [15:0] v; v = (w3 + (i3 && 64'sh3e0bfb20cd29ffac)); for (int k=0;k<5;k++) if ((i2 - i0[3:0])) v = v + (r3 & i0[1]); else v[12] = (~|(i4[i2[3:0] +: 36])); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
