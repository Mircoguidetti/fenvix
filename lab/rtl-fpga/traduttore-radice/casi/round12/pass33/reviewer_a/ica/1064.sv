module t(input clk, input signed [64:0] i0, input signed [64:0] i1, input signed [6:0] i2, input [6:0] i3, input [32:0] i4, output [6:0] o0, output [32:0] o1, output signed [6:0] o2, output [15:0] o3, output [64:0] o4, output logic [6:0] c0, output [63:0] qr0, output [63:0] qr1, output [6:0] qr2, output [15:0] qr3);
  logic signed [63:0] r0;
  logic [63:0] r1;
  logic signed [6:0] r2;
  logic signed [15:0] r3;
  function automatic [6:0] f0(input [32:0] x, input [63:0] y); f0 = ((x ~^ x) ^ 16'h8000); endfunction
  function automatic signed [63:0] f1(input [63:0] x, input [63:0] y); f1 = (x ~^ x); if ((y ? x : x[x[3:0] +: 36])) f1 = f1 ^ (y | x[y[4:0] +: 13]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (y[53:18] ~^ y); endfunction
  assign o0 = i4[18];
  wire signed [64:0] w0 = ((r2 + i1[13:8]) >= (i2 - i4));
  assign o1 = 33'({(-16'h58a1), 16'(i4[0:0])});
  wire signed [64:0] w1 = (signed'(i3) ? 33'sh1 : (64'sh8000000000000000 && r1[8:7]));
  assign o2 = (((i0[w1[4:0] +: 9] & w1) <<< i3[6:0]) ? (w0 ~^ (r2[1:1] - r1)) : ({1{64'shffffffffffffffff}} % 7));
  wire signed [64:0] w2 = ((7'h61 >= r3) == {w1});
  assign o3 = ({(r0 ^ r3), (-w2), f0(w0, w1)} ^ (i2 <= i2));
  assign o4 = (((64'sh8000000000000000 + w0) + 33'(i0[r0[4:0] +: 34])) && $signed(65'(w1)));
  wire [64:0] w4 = ($signed(w1) * 33'she844acfa);
  always_ff @(posedge clk) begin
    r0 <= (((i3 << 31) * i3) - ((i4 < i1) >= (7'h7f & 33'h6373def3)));
    case (i3[3:0]) 0: r1 <= f0(w0, {4{r0}}); 1, 2: r1 <= w4[i4[3:0] +: 36]; 3'sh7: r1 <= (33'sh0 & w4); default: r1 <= {i3[5:3], w2, 64'hffffffffffffffff}; endcase
    if (65'(r1)) r2 <= {(w0 > 16'sh0), f0(r1, 64'hffffffffffffffff), (r1[3] - i2)}; else r2 <= (i2 | r3);
    case (i4[2:0]) 0: r3 <= (&((i1 >>> 31))); 1, 2: r3 <= signed'((w4[49:0] + r0)); 3'h1: r3 <= signed'(r3); default: r3 <= (i4 / 10); endcase
  end
  always_comb begin logic [6:0] v; v = (64'(w1) <= 16'(r3[0:0])); for (int k=0;k<2;k++) if ((w1 >= i1[r2[4:0] +: 10])) v = v + (-i0[v[4:0] +: 30]); else v[1] = (i2 / 3); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
