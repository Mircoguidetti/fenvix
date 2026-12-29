module t(input clk, input [199:0] i0, input signed [199:0] i1, input [199:0] i2, input [31:0] i3, input [199:0] i4, output signed [39:0] o0, output [7:0] o1, output signed [7:0] o2, output signed [3:0] o3, output [39:0] o4, output logic [31:0] c0, output [199:0] qr0, output [39:0] qr1, output [199:0] qr2, output [199:0] qr3);
  logic signed [199:0] r0;
  logic [39:0] r1;
  logic [199:0] r2;
  logic signed [199:0] r3;
  function automatic [3:0] f0(input signed [7:0] x, input [7:0] y); f0 = 4'sh1; if ((y > y)) f0 = f0 ^ {y, x}; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + x; endfunction
  function automatic [199:0] f1(input [7:0] x, input signed [39:0] y); f1 = (32'h0 <= x); if ((~x)) f1 = f1 ^ (y != x[2:0]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (y[3:0] & x); endfunction
  assign o0 = (r2 ^ (f0(i4, i0) || {2{i4}}));
  assign o1 = {40'((i2[27:24] ~^ r1)), ($countones(4'sha) ^ (40'h1 % 4))};
  wire signed [39:0] w1 = (~(i4 + r0[154]));
  assign o2 = (|(f1({2{r3}}, {3{r3[71:0]}})));
  assign o3 = (((4'h0 & r2[197:181]) ~^ (i1[148] & 8'sh2c)) | ($signed(i4) / 3));
  wire signed [199:0] w3 = ((r2[131:3] - 8'hcb) > {i3, r0[64:0]});
  assign o4 = $countones(($countones(r2) ? (w3[89:0] & i4[r0[6:0] +: 23]) : (i4 < r3)));
  always_ff @(posedge clk) begin
    if (i2) r0 <= $unsigned(f1(i4, r1)); else r0 <= (i4[176:87] - r1[i0[4:0] +: 9]);
    case (r1[4:0]) 0: r1 <= ((r1 ? w3[36:19] : w3[28:0]) * f0(r1, 40'h8000000000)); 1, 2: r1 <= (signed'(w1[28:0]) << 7); 3'sh0: r1 <= i1[73]; default: r1 <= (40'h8000000000 == 32'sh0); endcase
    r2 <= $countones(i2[56]); r2[w1[5:0] +: 100] <= (i4[29:0] ~^ (r0[88:0] % 3));
    case (r2[6:0]) 0: r3 <= ((~|(i4[112:0])) * (r2 == i3[26:0])); 1, 2: r3 <= {(64'sh1 && r2), {4{r2[84]}}, $countones(r2)}; 3'sh6: r3 <= {4{i4}}; default: r3 <= (i0[16:0] < i0); endcase
  end
  always_comb begin logic [31:0] v; v = ((~w3[33:0]) ? 4'(i2) : (i3[11:0] >>> r2[2:0])); for (int k=0;k<2;k++) if ((40'h0 & i1[r2[6:0] +: 16])) v = v + f1(i2, i2[91:76]); else v[25] = i2; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
