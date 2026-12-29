module t(input clk, input signed [2:0] i0, input [0:0] i1, input [0:0] i2, input signed [0:0] i3, input signed [31:0] i4, output [12:0] o0, output signed [2:0] o1, output [31:0] o2, output signed [7:0] o3, output [7:0] o4, output logic [12:0] c0, output [0:0] qr0, output [31:0] qr1, output [31:0] qr2, output [7:0] qr3);
  logic signed [0:0] r0;
  logic signed [31:0] r1;
  logic [31:0] r2;
  logic [7:0] r3;
  function automatic [7:0] f0(input [0:0] x, input signed [7:0] y); f0 = (^(signed'(y))); endfunction
  function automatic signed [31:0] f1(input signed [12:0] x, input signed [7:0] y); f1 = 3'((13'h1000 <<< y[4:0])); endfunction
  assign o0 = f1(((r1[31] ~^ i2) * f1(r1, i4[29:23])), r0);
  assign o1 = (($unsigned(i3) - (1'h1 + i1)) / 10);
  assign o2 = (((-i2) - signed'(r1)) <= {4{3'(i3)}});
  assign o3 = {(~&(signed'(r1))), (i4[22] + (r0 & 8'sh0)), r2};
  wire [12:0] w3 = $unsigned((i0 & r1[17:0]));
  assign o4 = ((~(r2 & r1)) - 13'((r2[12:11] >>> w3[3:0])));
  wire [12:0] w4 = ((8'h54 || i3) ^ (w3[i2 +: 8] > i2));
  always_ff @(posedge clk) begin
    case (w3[2:0]) 0: r0 <= ({r3} > (i1 + r3)); 1, 2: r0 <= signed'((i4 & 3'h4)); 3'sh4: r0 <= (w4 >>> i0); default: r0 <= $signed(i1); endcase
    r1 <= $unsigned(i1);
    r2 <= ((~(i2 ~^ i3)) - (8'(r1[15:8]) >= (r1[0] & i3)));
    r3 <= (i1 << 33); r3[w3[2:0] +: 1] <= 3'((i3 >= i1));
  end
  always_comb begin logic [12:0] v; v = ((r1[w3[3:0] +: 17] ~^ 3'h6) ^ (r1 != i0[1])); for (int k=0;k<4;k++) if ({w4, i4, r2}) v = v + w4; else v[2] = (r2 * r2); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
