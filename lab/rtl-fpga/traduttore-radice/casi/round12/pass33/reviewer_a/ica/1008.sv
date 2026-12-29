module t(input clk, input signed [31:0] i0, input signed [3:0] i1, input [7:0] i2, input [199:0] i3, input signed [199:0] i4, output [3:0] o0, output [39:0] o1, output [3:0] o2, output [199:0] o3, output [7:0] o4, output logic [7:0] c0, output [3:0] qr0, output [31:0] qr1, output [39:0] qr2, output [3:0] qr3);
  logic [3:0] r0;
  logic signed [31:0] r1;
  logic signed [39:0] r2;
  logic signed [3:0] r3;
  function automatic signed [3:0] f0(input [3:0] x, input signed [39:0] y); f0 = ((y[y[2:0] +: 30] ~^ y) >> 64); endfunction
  function automatic [3:0] f1(input [199:0] x, input signed [39:0] y); f1 = (!((~x))); endfunction
  assign o0 = (8'h6e ~^ (-(r0[i0[0:0] +: 2] | i2)));
  wire [39:0] w0 = $unsigned((r0[1] ^ r1));
  assign o1 = (i4 != {1{$countones(i2)}});
  assign o2 = 32'(r1[7]);
  wire [31:0] w2 = 40'((40'hfc8e3038a2 ^ 8'h1));
  assign o3 = (-f0((i2[0] ? r2 : i0), (r3[1:0] + 4'hf)));
  wire signed [3:0] w3 = ((w2[21:14] - i0) << i3[6:0]);
  assign o4 = $signed(((40'h8000000000 * r3) ^ (w3 ^ i1[0:0])));
  always_ff @(posedge clk) begin
    if ((4'h0 >= i3[166])) r0 <= r2; else r0 <= (w3 >>> 7);
    if ((w3 * i4[80:0])) r1 <= (w2[9:0] * $unsigned(r1[25:0])); else r1 <= $unsigned(r1);
    case (w0[6:0]) 0: r2 <= ({w0, 64'h8000000000000000} << i2[4:0]); 1, 2: r2 <= ({r1} ^ (w2[5:4] - i2[i2[1:0] +: 4])); 3'h0: r2 <= (i0 ~^ r3[2:1]); default: r2 <= (i1 && w2); endcase
    r3 <= (4'((i1 & w3[2:0])) ^ $signed((r1 && 64'h0)));
  end
  always_comb begin logic [7:0] v; v = (w3 ? (r1 >= r2[2:0]) : f1(8'hff, i1)); for (int k=0;k<5;k++) if ({r2}) v = v + (^(i3)); else v[5] = (i3[11] & i0[1:1]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
