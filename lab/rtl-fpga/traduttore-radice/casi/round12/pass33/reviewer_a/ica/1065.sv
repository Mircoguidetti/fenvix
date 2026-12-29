module t(input clk, input [7:0] i0, input signed [31:0] i1, input [12:0] i2, input [2:0] i3, input signed [2:0] i4, output [31:0] o0, output signed [31:0] o1, output [7:0] o2, output [0:0] o3, output signed [2:0] o4, output logic [0:0] c0, output [7:0] qr0, output [2:0] qr1, output [2:0] qr2, output [7:0] qr3);
  logic signed [7:0] r0;
  logic signed [2:0] r1;
  logic [2:0] r2;
  logic [7:0] r3;
  function automatic [12:0] f0(input signed [31:0] x, input [7:0] y); f0 = ((8'hff + y[x[2:0] +: 1]) ^ (y >> 3)); endfunction
  function automatic [2:0] f1(input signed [12:0] x, input [7:0] y); f1 = (y ^ x[7:2]); if ({y[5], 8'h80}) f1 = f1 ^ (x[5] ? 3'sh0 : x); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (!(13'h1000)); endfunction
  assign o0 = ({{8'h8c}, (i0 != 1'sh1), (i2 ~^ i3)} && ((i0 * r3) >>> 31));
  assign o1 = ((i4[0:0] ^ (i2[0] ^ 8'h24)) - (f1(r1, i3) && (r0 % 7)));
  wire signed [31:0] w1 = i2;
  assign o2 = 8'sh20;
  wire [2:0] w2 = ((r0 / 3) ^ 13'(i1[i4[2:0] +: 18]));
  assign o3 = {{{r3[5:1], r3[5:0]}, {i1, 32'hffffffff, r1}, (r0 - 8'h3d)}, i0, $signed({i4})};
  wire [2:0] w3 = $countones((i0 - w2));
  assign o4 = $countones($unsigned((w3[r2[0:0] +: 1] & r0)));
  wire [2:0] w4 = {2{(i1[w1[2:0] +: 25] >> 31)}};
  always_ff @(posedge clk) begin
    if ((-r3[0])) r0 <= $unsigned(32'(w4)); else r0 <= i1;
    case (r0[6:0]) 0: r1 <= ({4{8'h93}} > r3); 1, 2: r1 <= ((32'shde42cc2 << 33) < w3[1]); 3'sh4: r1 <= (i1 | r1[0]); default: r1 <= {w2, i3[1], i0}; endcase
    if (r3) r2 <= {w1[1:0], (i4 & i1), i1}; else r2 <= (32'h75967a8b + w4[1:0]);
    case (r2) 0: r3 <= i0; 1, 2: r3 <= w1[31:6]; 3'h0: r3 <= (i2 * w2); default: r3 <= (i1 >> w3); endcase
  end
  always_comb begin logic [0:0] v; v = ((i3 >>> r2) % 3); for (int k=0;k<3;k++) if ((w4[1] ~^ i3[i3[0:0] +: 2])) v = v + (w2 <= r1); else v[0] = (i1[w1[2:0] +: 23] >> 32); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
