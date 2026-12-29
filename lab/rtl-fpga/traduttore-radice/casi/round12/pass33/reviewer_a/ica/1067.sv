module t(input clk, input [7:0] i0, input signed [2:0] i1, input signed [31:0] i2, input [12:0] i3, input signed [7:0] i4, output signed [12:0] o0, output [7:0] o1, output signed [31:0] o2, output signed [0:0] o3, output signed [31:0] o4, output logic [2:0] c0, output [7:0] qr0, output [31:0] qr1, output [0:0] qr2, output [0:0] qr3);
  logic [7:0] r0;
  logic signed [31:0] r1;
  logic [0:0] r2;
  logic signed [0:0] r3;
  function automatic [2:0] f0(input [2:0] x, input [0:0] y); f0 = (x[0:0] && y); if ((x[0:0] << 64)) f0 = f0 ^ (x ? 13'she12 : y); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (x[y +: 1] % 3); endfunction
  function automatic [0:0] f1(input [2:0] x, input signed [31:0] y); f1 = (x << y[2:0]); if ((y <= 8'ha4)) f1 = f1 ^ (x * x[y[0:0] +: 1]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + 13'(x[0]); endfunction
  assign o0 = 1'($countones({4{r3}}));
  assign o1 = $signed((-(r0[4:4] + 13'hbbe)));
  assign o2 = $signed((i3[2] % 4));
  wire signed [12:0] w2 = (-{r3, r0, 1'sh0});
  assign o3 = (((~r3) && (i3 << i4[6:0])) ? signed'(f0(13'h1000, r3)) : ((8'h80 >>> w2[3:0]) ? (!(r0)) : (r0 && 3'sh1)));
  wire signed [0:0] w3 = $unsigned((-w2));
  assign o4 = (i1 << 31);
  always_ff @(posedge clk) begin
    r0 <= (r1 ^ i3); r0[i4[0:0] +: 6] <= 3'((w2 - i3));
    r1 <= ({3{(r1[28] - w2)}} ? ((-i0) * (r2 | i0[i0[0:0] +: 6])) : ((r3 + i4) + (~r0)));
    case (i2[3:0]) 0: r2 <= f1(1'(13'sh6e4), (i3 <<< r2)); 1, 2: r2 <= ($signed(i2) ^ (i1 + w3)); 3'h0: r2 <= f1(i4, r1[15:0]); default: r2 <= (-i1); endcase
    r3 <= i3;
  end
  always_comb begin logic [2:0] v; v = (3'h3 >>> i3[2:0]); for (int k=0;k<5;k++) if ((i3 ? r2 : w2)) v = v + (8'sh80 ~^ r0); else v[0] = (w3 ? r1 : r3); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
