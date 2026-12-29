module t(input clk, input signed [0:0] i0, input signed [0:0] i1, input [0:0] i2, input [12:0] i3, input signed [0:0] i4, output signed [0:0] o0, output signed [0:0] o1, output [2:0] o2, output signed [12:0] o3, output [12:0] o4, output logic [7:0] c0, output [7:0] qr0, output [0:0] qr1, output [31:0] qr2, output [31:0] qr3);
  logic signed [7:0] r0;
  logic [0:0] r1;
  logic signed [31:0] r2;
  logic [31:0] r3;
  function automatic [7:0] f0(input [12:0] x, input [12:0] y); f0 = ((x >> 1) << 1); endfunction
  function automatic [7:0] f1(input signed [12:0] x, input signed [7:0] y); f1 = (y[1:0] + x); if ((x == x[7:4])) f1 = f1 ^ (-x); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + 3'(y); endfunction
  assign o0 = ({f1(r0, i2), (i4 >> i4)} | (r3[7:1] == 8'h1));
  assign o1 = (signed'((~r0[1:0])) ~^ ((~|(r1)) != {4{i0}}));
  assign o2 = ((r3 | (i2 >= 13'sh568)) & {(i0 / 10)});
  wire [12:0] w2 = (i0 ? {i1} : r2);
  assign o3 = ((32'(i2) ? (r1 / 10) : f1(i1, r1)) % 4);
  wire signed [2:0] w3 = r0;
  assign o4 = {({w2[i4 +: 8], r1} | (i1 % 3)), ((i3[3] <= r1) >= 3'(r1))};
  always_ff @(posedge clk) begin
    r0 <= {r3, w3, i3}; r0[w2[1:0] +: 4] <= {i2, (13'sh1 >> r3[6:0])};
    case (w2[2:0]) 0: r1 <= (-$countones(i1)); 1, 2: r1 <= ((-r1) - $unsigned(r3[11])); 3'h1: r1 <= 32'hffffffff; default: r1 <= (w2 << 32); endcase
    if (r2) r2 <= i3; else r2 <= (i1 ~^ r3);
    if ((w2 << 7)) r3 <= r0; else r3 <= (i1 ? r2[0] : r0);
  end
  always_comb begin logic [7:0] v; v = ((!(r1)) % 7); for (int k=0;k<2;k++) if ((8'sh1 - 1'sh1)) v = v + (v ~^ v); else v[2] = {i0, i2}; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
