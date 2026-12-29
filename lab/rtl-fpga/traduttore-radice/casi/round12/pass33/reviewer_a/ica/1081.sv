module t(input clk, input [31:0] i0, input signed [199:0] i1, input [7:0] i2, input signed [31:0] i3, input signed [7:0] i4, output [39:0] o0, output signed [3:0] o1, output [39:0] o2, output [3:0] o3, output [7:0] o4, output logic [39:0] c0, output [3:0] qr0, output [199:0] qr1, output [199:0] qr2, output [31:0] qr3);
  logic [3:0] r0;
  logic [199:0] r1;
  logic signed [199:0] r2;
  logic signed [31:0] r3;
  function automatic signed [31:0] f0(input [39:0] x, input signed [7:0] y); f0 = {4'h4}; if (200'(x)) f0 = f0 ^ (&(y)); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y[0:0] / 4); endfunction
  function automatic [39:0] f1(input [199:0] x, input [3:0] y); f1 = 8'h1; if ((y >> x[4:0])) f1 = f1 ^ (x[x[6:0] +: 32] > x[35:0]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (x && x[86:36]); endfunction
  assign o0 = (((8'h0 && 4'h8) ? (r3 ? i1 : r2[143:89]) : (r3 <<< r3[2:0])) | ((~i0[14:0]) ? (^(i3[26:3])) : (i4[5:4] >> 1)));
  assign o1 = r1[162:9];
  wire signed [7:0] w1 = $signed({3{r1[112:0]}});
  assign o2 = $unsigned(((i2 - i0[17:16]) ? (i3 != i2) : 40'(8'sh80)));
  wire signed [31:0] w2 = ((i3[6:0] - i3) | (i4 * r0[2:1]));
  assign o3 = {1{signed'((r3[13] > i2))}};
  wire [3:0] w3 = (i1 + (r1[35] | r0[i2[0:0] +: 3]));
  assign o4 = $signed(i3);
  always_ff @(posedge clk) begin
    case (r3[6:0]) 0: r0 <= (&((i3[12:4] || w3))); 1, 2: r0 <= ((~w3[0:0]) ? signed'(i4[4]) : (-r3)); 3'sh0: r0 <= $countones(r1[95:42]); default: r0 <= 32'(64'hbec644cdfdfa24f3); endcase
    r1 <= (r0[0:0] & (-(~64'he6ef12bd8fabbec5)));
    case (i1[2:0]) 0: r2 <= $countones((i1 % 3)); 1, 2: r2 <= f0((w2[23:0] ? i4[0] : i1[187:57]), (i1 ^ 32'shffffffff)); 3'h0: r2 <= (40'h1 | r0); default: r2 <= $unsigned(w3); endcase
    case (w1[4:0]) 0: r3 <= f1((i3 ? w1 : i1[76:57]), $unsigned(w2)); 1, 2: r3 <= r3; 3'h3: r3 <= signed'(64'sh0); default: r3 <= {1{r2}}; endcase
  end
  always_comb begin logic [39:0] v; v = {1{(-i3)}}; for (int k=0;k<4;k++) if ((r1 && i1[147:73])) v = v + (v[i1[2:0] +: 26] ^ w1[7]); else v[8] = (-i0[w3[2:0] +: 22]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
