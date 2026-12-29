module t(input clk, input [199:0] i0, input signed [7:0] i1, input signed [39:0] i2, input signed [7:0] i3, input signed [31:0] i4, output [7:0] o0, output signed [3:0] o1, output signed [199:0] o2, output signed [39:0] o3, output [3:0] o4, output logic [39:0] c0, output [31:0] qr0, output [7:0] qr1, output [31:0] qr2, output [3:0] qr3);
  logic signed [31:0] r0;
  logic [7:0] r1;
  logic [31:0] r2;
  logic [3:0] r3;
  function automatic [31:0] f0(input [3:0] x, input signed [31:0] y); f0 = x[1:0]; endfunction
  function automatic [3:0] f1(input signed [199:0] x, input [199:0] y); f1 = $countones((40'h8c62b3a80c * y[3])); endfunction
  assign o0 = {3{((i1 && i3) || (i2 <= r0))}};
  wire signed [31:0] w0 = (r0 != (32'sh0 >> 64));
  assign o1 = 8'(i3);
  assign o2 = (((-i1) || i1[i0[0:0] +: 6]) & ((i2 >>> 31) || (~i2)));
  assign o3 = (((-i4[w0[1:0] +: 28]) >> 1) - $countones({r0[26:0]}));
  assign o4 = $unsigned((~^({w0[27:26]})));
  always_ff @(posedge clk) begin
    case (i0[2:0]) 0: r0 <= (f0(r3, 32'hdd8c2b8a) ~^ (i3[1:0] & i4[15:0])); 1, 2: r0 <= ((r2[i3[3:0] +: 14] >= i2[30:1]) >= (&(i0[27:21]))); 3'sh0: r0 <= $unsigned(r1); default: r0 <= (i4[11] << 3); endcase
    case (i3[2:0]) 0: r1 <= ((i1 >> r0[4:0]) <<< r1[6:0]); 1, 2: r1 <= {r1[0:0], $signed(i2), (i1[1] > w0[22])}; 3'h3: r1 <= i1; default: r1 <= {i0, i4}; endcase
    r2 <= (8'((-r0[i1[2:0] +: 23])) < ((i0 | r1) >>> r0[2:0]));
    r3 <= (i1 ^ 8'sh3f); r3[i4[0:0] +: 3] <= ((r1 ^ i3[2:2]) | 200'(i1));
  end
  always_comb begin logic [39:0] v; v = (~{r0[19:1], i1, i4[25:4]}); for (int k=0;k<4;k++) if ({r0, i2, r3}) v = v + {4{w0}}; else v[22] = (i3 * r2[18:0]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
