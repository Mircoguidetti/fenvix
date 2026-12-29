module t(input clk, input signed [39:0] i0, input [199:0] i1, input [39:0] i2, input signed [3:0] i3, input [39:0] i4, output signed [3:0] o0, output signed [31:0] o1, output [39:0] o2, output [7:0] o3, output [199:0] o4, output logic [31:0] c0, output [31:0] qr0, output [31:0] qr1, output [7:0] qr2, output [3:0] qr3);
  logic signed [31:0] r0;
  logic signed [31:0] r1;
  logic signed [7:0] r2;
  logic [3:0] r3;
  function automatic [199:0] f0(input [31:0] x, input [7:0] y); f0 = (~(y - y[7:0])); endfunction
  function automatic [31:0] f1(input [31:0] x, input [199:0] y); f1 = (y[x[6:0] +: 16] ? x[31:4] : x); if ((-x[8:0])) f1 = f1 ^ x; for (int k=0;k<3;k++) f1 = {f1, 1'b0} + y[59]; endfunction
  assign o0 = (~&(({i2, i3[r0[0:0] +: 3], i3} && $signed(64'h0))));
  wire [7:0] w0 = (r1 + 4'(40'hffffffffff));
  assign o1 = r2;
  assign o2 = (i0[r3[3:0] +: 23] >= {{i4[4:0], i3}});
  assign o3 = {i0[36:26], ((i0 >>> r3) + (i4[r1[1:0] +: 35] >= r1[31:0])), (~(r3 || r2))};
  assign o4 = i4[35:2];
  always_ff @(posedge clk) begin
    if (i0[26:0]) r0 <= {(r2[2:0] * r0[r0[1:0] +: 26])}; else r0 <= i2;
    case (r1[4:0]) 0: r1 <= r1; 1, 2: r1 <= (~(-i1)); 3'sh2: r1 <= (i3[0] != r1); default: r1 <= $countones(r3); endcase
    r2 <= (r2[3] && ((r3 ^ r2) | (r0 || i3)));
    r3 <= {2{((~i4) >>> 3)}};
  end
  always_comb begin logic [31:0] v; v = $unsigned($unsigned(r1)); for (int k=0;k<2;k++) if ((32'sh2ebf62d7 < w0[4:1])) v = v + $unsigned(r2); else v[3] = (r3 * i3); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
