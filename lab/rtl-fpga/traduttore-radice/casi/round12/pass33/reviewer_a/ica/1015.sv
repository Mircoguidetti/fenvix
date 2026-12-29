module t(input clk, input [7:0] i0, input [12:0] i1, input signed [12:0] i2, input [31:0] i3, input [7:0] i4, output [2:0] o0, output signed [7:0] o1, output [12:0] o2, output [2:0] o3, output signed [31:0] o4, output logic [31:0] c0, output [31:0] qr0, output [31:0] qr1, output [0:0] qr2, output [12:0] qr3);
  logic [31:0] r0;
  logic [31:0] r1;
  logic [0:0] r2;
  logic [12:0] r3;
  function automatic signed [7:0] f0(input signed [31:0] x, input [2:0] y); f0 = ((y ^ y) <= (32'h0 + 3'h4)); endfunction
  function automatic signed [31:0] f1(input signed [2:0] x, input [12:0] y); f1 = ((y[x[1:0] +: 9] ~^ y) > 3'sh7); endfunction
  assign o0 = f0((signed'(r2) * (i2[4:0] + i1)), ((i4 ? r2 : i1) / 3));
  assign o1 = i3;
  assign o2 = f0(((r0[18] >>> 1) ~^ r3[i3[1:0] +: 8]), (~$unsigned(r2)));
  assign o3 = {3{((1'h1 << 7) || signed'(r2))}};
  wire [2:0] w3 = ((|(i0)) ? (i0 + i1) : 8'shf3);
  assign o4 = r2;
  always_ff @(posedge clk) begin
    r0 <= (13'h0 || i0); r0[r0[3:0] +: 2] <= ((r0 ~^ i3) ~^ w3);
    r1 <= (|(r1[i1[3:0] +: 3])); r1[w3[1:0] +: 29] <= f1({3{r3}}, (i4 >>> r3[3:0]));
    r2 <= (w3 <= ((i4 < 8'sh1) >= (i3 + i4)));
    case (i4[4:0]) 0: r3 <= ((i3 ^ r0) | $signed(r3)); 1, 2: r3 <= (32'hffffffff * 3'(8'she9)); 3'h4: r3 <= (i0[4] ~^ r1[16:15]); default: r3 <= (i2 + i2); endcase
  end
  always_comb begin logic [31:0] v; v = (-(r2 | i0)); for (int k=0;k<5;k++) if ((i3 + i1)) v = v + (r3[r2 +: 9] >= i2); else v[11] = (r3 % 5); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
