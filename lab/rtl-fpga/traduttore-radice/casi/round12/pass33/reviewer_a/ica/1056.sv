module t(input clk, input [2:0] i0, input [7:0] i1, input [7:0] i2, input [31:0] i3, input [31:0] i4, output [12:0] o0, output signed [31:0] o1, output [0:0] o2, output [0:0] o3, output signed [0:0] o4, output logic [2:0] c0, output [12:0] qr0, output [12:0] qr1, output [2:0] qr2, output [12:0] qr3);
  logic signed [12:0] r0;
  logic signed [12:0] r1;
  logic [2:0] r2;
  logic [12:0] r3;
  function automatic [0:0] f0(input [12:0] x, input signed [0:0] y); f0 = (3'h4 << 64); if ($signed(8'sh0)) f0 = f0 ^ (x[0] * 8'h80); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + x; endfunction
  function automatic [31:0] f1(input [12:0] x, input signed [0:0] y); f1 = (x > y); if ({32'sh80000000, y}) f1 = f1 ^ y; for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (3'h3 >= 3'h4); endfunction
  assign o0 = {13'((i2 < r0[0])), $unsigned((i1 - r0[i2[1:0] +: 7]))};
  wire [2:0] w0 = (~i2);
  assign o1 = i4;
  assign o2 = {1{i2}};
  assign o3 = ($countones((|(i0[2]))) || (~|((r0[r2[0:0] +: 12] / 3))));
  assign o4 = signed'(((r0 / 5) ^ (i0 % 3)));
  always_ff @(posedge clk) begin
    case (i1[6:0]) 0: r0 <= r1; 1, 2: r0 <= f1({3{32'h0}}, (i2 % 5)); 3'h2: r0 <= (w0 & w0[1]); default: r0 <= {r0, r1}; endcase
    if ((r3[3:3] / 3)) r1 <= i4; else r1 <= (i3 << r2);
    if ((-w0)) r2 <= ((i3 && i0) - (w0 << w0)); else r2 <= $unsigned(32'h1);
    r3 <= (-i1[2:0]); r3[i4[2:0] +: 2] <= (signed'(r3) << i4[6:0]);
  end
  always_comb begin logic [2:0] v; v = 3'((!(r1))); for (int k=0;k<4;k++) if ((r3[i4[1:0] +: 10] ? 13'h1000 : i3)) v = v + {2{r2}}; else v[0] = (r3 ? i4[8] : i0[1:0]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
