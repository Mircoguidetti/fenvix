module t(input clk, input signed [129:0] i0, input [127:0] i1, input [127:0] i2, input [0:0] i3, input signed [30:0] i4, output [0:0] o0, output [129:0] o1, output signed [127:0] o2, output [127:0] o3, output signed [129:0] o4, output logic [127:0] c0, output [0:0] qr0, output [0:0] qr1, output [30:0] qr2, output [0:0] qr3);
  logic signed [0:0] r0;
  logic signed [0:0] r1;
  logic signed [30:0] r2;
  logic signed [0:0] r3;
  function automatic [63:0] f0(input signed [30:0] x, input [129:0] y); f0 = ((^(x[25])) >= 130'(x)); endfunction
  function automatic signed [94:0] f1(input [129:0] x, input signed [127:0] y); f1 = {x, 64'h1, y[77:42]}; if ({64'h8000000000000000, 64'shffffffffffffffff, x}) f1 = f1 ^ (y | x[98]); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + {y[y[5:0] +: 17]}; endfunction
  assign o0 = {r0, $signed((i4 <= r3))};
  assign o1 = signed'(i4);
  assign o2 = ($unsigned((64'sh8000000000000000 ? 64'sh8000000000000000 : r2)) - {{1{i0}}, (r2 ^ i2)});
  wire [30:0] w2 = $countones((i1[66:24] == i1));
  assign o3 = {((i4 <= i1[45:0]) && (!(i4[11:0]))), (i1[53:44] & (r0 + w2[19:0]))};
  assign o4 = ((r1 / 4) >>> 1);
  wire signed [94:0] w4 = r0;
  always_ff @(posedge clk) begin
    case (r3) 0: r0 <= $signed($unsigned(r2[14:3])); 1, 2: r0 <= {(w4 <<< r0), f0(r1, 64'sh49c11c241e762ed3)}; 3'sh4: r0 <= (~r2[i3 +: 11]); default: r0 <= (i4 + i2); endcase
    case (r0) 0: r1 <= i3; 1, 2: r1 <= 130'((r0 >> 1)); 3'sh4: r1 <= i2; default: r1 <= (r0 >= i3); endcase
    r2 <= (64'h0 - 64'h11f2e3757cf54c44); r2[r2[3:0] +: 11] <= signed'((i2 * i1[22:0]));
    case (r0) 0: r3 <= ((r3 ~^ w2) - w2); 1, 2: r3 <= ((~64'sh0) & (i2[19:0] + i4)); 3'h0: r3 <= (w2 % 10); default: r3 <= i3; endcase
  end
  always_comb begin logic [127:0] v; v = 1'sh1; for (int k=0;k<5;k++) if ({r1}) v = v + i2[13:0]; else v[104] = {i2}; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
