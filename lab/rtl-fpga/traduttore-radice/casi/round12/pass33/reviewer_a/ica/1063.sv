module t(input clk, input [15:0] i0, input [64:0] i1, input [63:0] i2, input [64:0] i3, input [15:0] i4, output [64:0] o0, output [15:0] o1, output [64:0] o2, output [15:0] o3, output [63:0] o4, output logic [15:0] c0, output [63:0] qr0, output [64:0] qr1, output [32:0] qr2, output [6:0] qr3);
  logic signed [63:0] r0;
  logic [64:0] r1;
  logic signed [32:0] r2;
  logic [6:0] r3;
  function automatic [32:0] f0(input [15:0] x, input [63:0] y); f0 = $signed(x[6:6]); if ((y >= x)) f0 = f0 ^ $signed(y[y[4:0] +: 17]); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (x[5:1] ^ 7'h7e); endfunction
  function automatic [63:0] f1(input [32:0] x, input signed [64:0] y); f1 = (^((x[y[2:0] +: 26] + y))); endfunction
  assign o0 = ($unsigned((i2 ^ i2[54:0])) <<< r3[4:0]);
  wire signed [15:0] w0 = signed'((64'h1e1f5c6b2b3a605a << i3[3:0]));
  assign o1 = ((r1[57:0] + {r1[r3[4:0] +: 33], i4}) ? 64'h1f25c6e0b16dd140 : ((r3[r1[1:0] +: 1] < 64'sh860dce240f3e64cc) & (64'h1 % 4)));
  assign o2 = {w0, $signed(r2)};
  assign o3 = {({r2[i2[1:0] +: 28]} | (i4 | i2[41]))};
  wire signed [6:0] w3 = ((-r2[12:1]) >>> i4[4:0]);
  assign o4 = ({(w3 ? w3 : w3)} | $unsigned((w0[r3[1:0] +: 13] < 7'h40)));
  always_ff @(posedge clk) begin
    r0 <= {r3[w3[1:0] +: 4], 16'h1, r0[6:0]}; r0[i0[3:0] +: 45] <= r3[2:1];
    r1 <= (((w0 >= i2) ~^ f1(i2[39], r2[21:0])) & ($signed(r2) ? (i0 && r0) : (i4[4] % 5)));
    if ($unsigned(i4)) r2 <= (64'hee8f7c11be28c487 >>> 1); else r2 <= $signed(r2[0:0]);
    if ((i2[31:0] ^ i1)) r3 <= (65'(i3[60]) ^ r1[r2[5:0] +: 2]); else r3 <= (r1[r3[3:0] +: 39] + r0);
  end
  always_comb begin logic [15:0] v; v = (~(w3[0] > r2)); for (int k=0;k<5;k++) if ({4{i2[r2[4:0] +: 26]}}) v = v + (r3 <= r1); else v[8] = (r0 ^ i1[5:0]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
