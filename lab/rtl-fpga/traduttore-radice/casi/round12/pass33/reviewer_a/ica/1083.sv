module t(input clk, input [32:0] i0, input signed [32:0] i1, input [15:0] i2, input signed [32:0] i3, input [32:0] i4, output signed [32:0] o0, output signed [6:0] o1, output signed [64:0] o2, output signed [64:0] o3, output [64:0] o4, output logic [32:0] c0, output [63:0] qr0, output [64:0] qr1, output [32:0] qr2, output [15:0] qr3);
  logic [63:0] r0;
  logic signed [64:0] r1;
  logic signed [32:0] r2;
  logic signed [15:0] r3;
  function automatic [6:0] f0(input [15:0] x, input signed [63:0] y); f0 = (~(y & x)); endfunction
  function automatic [32:0] f1(input signed [6:0] x, input [6:0] y); f1 = ($countones(x[1:0]) % 10); endfunction
  assign o0 = ({3{(r2 | 64'h1)}} + (~16'(r1[i2[4:0] +: 27])));
  assign o1 = f0(((i3 << 7) ? (r0[16:0] < i2[9:9]) : (i0[18:17] ~^ r2)), (i1[29] | (i1 >>> i0[4:0])));
  wire [64:0] w1 = ({i0[r3[2:0] +: 23], i2} && (r2 || r3[9]));
  assign o2 = ((f1(i0[r1[1:0] +: 29], i3) << i1[4:0]) != f1((r2 & r2), (i1 >> w1[2:0])));
  wire [32:0] w2 = {4{f0(i3, i3)}};
  assign o3 = r3;
  assign o4 = (-((-i3[23:0]) * {w2[14:0], i1[i4[2:0] +: 19]}));
  always_ff @(posedge clk) begin
    r0 <= (~^(((r3 | i2[w1[2:0] +: 3]) << i3[6:0])));
    if ((w1 * r0[i0[4:0] +: 9])) r1 <= ({4{r1}} && (i4[5:0] % 4)); else r1 <= (r3[15] ? 64'sh8c7b940d3a26830 : w2);
    case (r2[3:0]) 0: r2 <= ((w1 % 4) != 65'(r1)); 1, 2: r2 <= (-(w1 ^ r3)); 3'h2: r2 <= (i1[16:0] <<< r2[3:0]); default: r2 <= (r0[17:1] && 33'sh1ffffffff); endcase
    case (w2[2:0]) 0: r3 <= ((w2 - i4[i1[3:0] +: 3]) ? $signed(w1[48]) : {1{i2[3:0]}}); 1, 2: r3 <= ((i0[14:0] % 3) << 3); 3'h3: r3 <= {i3[29], i1[w1[1:0] +: 29]}; default: r3 <= r3[13:0]; endcase
  end
  always_comb begin logic [32:0] v; v = ((64'h1 <= i2) ~^ (w1 && i0)); for (int k=0;k<5;k++) if ({w1, 64'shd8ed3757547f2d27}) v = v + {r0, v[2], i3[23]}; else v[22] = signed'(i2); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
