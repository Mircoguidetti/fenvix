module t(input clk, input signed [6:0] i0, input [32:0] i1, input signed [15:0] i2, input [32:0] i3, input signed [32:0] i4, output signed [15:0] o0, output signed [63:0] o1, output [64:0] o2, output [6:0] o3, output [64:0] o4, output logic [63:0] c0, output [32:0] qr0, output [6:0] qr1, output [15:0] qr2, output [32:0] qr3);
  logic [32:0] r0;
  logic signed [6:0] r1;
  logic [15:0] r2;
  logic [32:0] r3;
  function automatic signed [64:0] f0(input signed [6:0] x, input [64:0] y); f0 = y; endfunction
  function automatic signed [6:0] f1(input [15:0] x, input [32:0] y); f1 = ({1{16'hffff}} & (y << 3)); endfunction
  assign o0 = {($countones(64'h1) | (r3 > 64'hffffffffffffffff))};
  assign o1 = (((i2[r3[3:0] +: 1] << 33) >>> i2[4:0]) | {(i2[8:0] * i4)});
  assign o2 = (~((64'hb1fc5a8e2714f39 ? r0 : r2) | (i0 / 7)));
  wire [63:0] w2 = (-33'(r0));
  assign o3 = ((-$signed(r2)) ~^ ((r1[3:0] % 5) >= (i1 ? w2 : 16'hffff)));
  assign o4 = ((^((33'h100000000 | r0))) * ((33'h1 | 7'h40) / 10));
  wire [32:0] w4 = ((r1 && 33'h1771be87d) != 33'sh131ff23d2);
  always_ff @(posedge clk) begin
    r0 <= {i2[8], i0[0:0], 33'h1}; r0[i0[3:0] +: 7] <= (f0(w4, w4) | {3{r0}});
    r1 <= (r0 & (f0(33'sh1, w2[i0[4:0] +: 33]) ? {i0[2], 64'hffffffffffffffff, w4} : r3));
    r2 <= (i4 | w4[23:19]); r2[r2[1:0] +: 10] <= {4{f1(w2, i4)}};
    r3 <= $signed(i3); r3[r3[4:0] +: 1] <= ($signed(i1[i3[3:0] +: 12]) ? (r3[6:3] % 4) : {2{16'sh1}});
  end
  always_comb begin logic [63:0] v; v = 7'((i4 ~^ w2)); for (int k=0;k<4;k++) if ((w4[17:0] - 64'h4ab829ddf6ba494f)) v = v + (r3 + w2[17]); else v[61] = {3{w2}}; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
