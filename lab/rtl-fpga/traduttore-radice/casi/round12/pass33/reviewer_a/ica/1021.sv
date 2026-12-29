module t(input clk, input signed [64:0] i0, input [32:0] i1, input [64:0] i2, input signed [63:0] i3, input [6:0] i4, output [15:0] o0, output [6:0] o1, output signed [64:0] o2, output [6:0] o3, output [64:0] o4, output logic [6:0] c0, output [32:0] qr0, output [64:0] qr1, output [6:0] qr2, output [64:0] qr3);
  logic signed [32:0] r0;
  logic signed [64:0] r1;
  logic signed [6:0] r2;
  logic [64:0] r3;
  function automatic [63:0] f0(input signed [63:0] x, input signed [32:0] y); f0 = (y ^ 64'hffffffffffffffff); if ((y[27:17] || y)) f0 = f0 ^ x[52:17]; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y ^ y); endfunction
  function automatic signed [6:0] f1(input [15:0] x, input [6:0] y); f1 = {(7'h40 + y), $unsigned(y), x}; endfunction
  assign o0 = (((i3 - 16'h8000) * (i4 | r1)) >>> i4[6:0]);
  wire [64:0] w0 = (!((~r2[0])));
  assign o1 = (i0[6] || $unsigned((r0 & i2[4:1])));
  wire signed [6:0] w1 = i2;
  assign o2 = 64'h0;
  assign o3 = ($signed((i0 ~^ r2[0])) ? {3{{2{r3[4:0]}}}} : $unsigned((w1 >> r0[3:0])));
  assign o4 = signed'(33'((w1 / 7)));
  wire [6:0] w4 = r1;
  always_ff @(posedge clk) begin
    case (r3[4:0]) 0: r0 <= (64'(i0) * {i4, r3}); 1, 2: r0 <= (~$signed(r1[43])); 3'sh1: r0 <= (~i0); default: r0 <= {i2, 64'h1}; endcase
    r1 <= i4[4];
    r2 <= (-w1[2:1]); r2[r0[1:0] +: 4] <= ({i1, r3[10:4]} || (33'sh1ffffffff - r3[53]));
    case (i0[6:0]) 0: r3 <= {(-w4[6]), (i2 << 1)}; 1, 2: r3 <= ((r2 && r1) - (~i0)); 3'h1: r3 <= {i2}; default: r3 <= {7'h0}; endcase
  end
  always_comb begin logic [6:0] v; v = 16'((7'h7f < i1[12:0])); for (int k=0;k<5;k++) if (64'hd6b86fc5fc2099df) v = v + (r0 ~^ i0[35:0]); else v[1] = r3; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
