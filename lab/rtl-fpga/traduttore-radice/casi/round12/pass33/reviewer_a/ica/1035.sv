module t(input clk, input signed [7:0] i0, input signed [3:0] i1, input [3:0] i2, input signed [7:0] i3, input signed [3:0] i4, output [31:0] o0, output [7:0] o1, output [199:0] o2, output signed [199:0] o3, output [39:0] o4, output logic [199:0] c0, output [31:0] qr0, output [31:0] qr1, output [7:0] qr2, output [39:0] qr3);
  logic [31:0] r0;
  logic signed [31:0] r1;
  logic signed [7:0] r2;
  logic [39:0] r3;
  function automatic [7:0] f0(input signed [3:0] x, input signed [199:0] y); f0 = 32'((y[90] << 1)); endfunction
  function automatic [39:0] f1(input signed [31:0] x, input signed [39:0] y); f1 = (8'sh1 + x[14]); if ({x, y, 32'shffffffff}) f1 = f1 ^ {x[23:0], x, 64'h8000000000000000}; for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (x ? y : x[29:0]); endfunction
  assign o0 = {((r1 % 5) | {r2})};
  wire signed [199:0] w0 = {1{(32'h128d8fe8 && 64'sh1)}};
  assign o1 = ((f0(r3, r2) & $signed(i3[2:0])) << 32);
  wire signed [7:0] w1 = $countones(8'sh76);
  assign o2 = {(r3 ^ {i0, i0})};
  assign o3 = {2{(~(-r0[7:0]))}};
  assign o4 = ((f1(r0, i2) - w0) + (200'(r1) & i4));
  always_ff @(posedge clk) begin
    r0 <= ((~(r1 - r0[30:17])) ~^ {(i2 >> 3), (32'shccdf0758 % 10), (-i3)});
    r1 <= $unsigned(r3); r1[i3[2:0] +: 20] <= ((i3[1:0] >> i0[6:0]) & i2);
    case (i4) 0: r2 <= signed'($signed(r0)); 1, 2: r2 <= ((r2[5:4] >> 32) || (~r2)); 3'h1: r2 <= (~|(i0[7:7])); default: r2 <= 8'(i4); endcase
    case (i4) 0: r3 <= {1{(r2 ~^ i4[2])}}; 1, 2: r3 <= i3[w1[1:0] +: 5]; 3'h1: r3 <= (r3[33:0] / 3); default: r3 <= {i0}; endcase
  end
  always_comb begin logic [199:0] v; v = 4'((r3 & i1)); for (int k=0;k<4;k++) if (8'(i2[3:1])) v = v + (64'h2c0062659229ad6a ^ 64'hffffffffffffffff); else v[106] = (8'h0 * 40'h8000000000); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
