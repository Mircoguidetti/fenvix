module t(input clk, input [3:0] i0, input [3:0] i1, input [31:0] i2, input signed [199:0] i3, input [31:0] i4, output signed [3:0] o0, output [7:0] o1, output signed [7:0] o2, output signed [3:0] o3, output [39:0] o4, output logic [39:0] c0, output [3:0] qr0, output [7:0] qr1, output [7:0] qr2, output [31:0] qr3);
  logic signed [3:0] r0;
  logic [7:0] r1;
  logic [7:0] r2;
  logic signed [31:0] r3;
  function automatic [199:0] f0(input signed [199:0] x, input signed [31:0] y); f0 = $unsigned(y); if ((y[29] << y[4:0])) f0 = f0 ^ $unsigned(x[25:0]); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + signed'(4'hd); endfunction
  function automatic [39:0] f1(input signed [199:0] x, input signed [3:0] y); f1 = (~(~&(x[x[6:0] +: 8]))); endfunction
  assign o0 = (4'hf >> r3[3:0]);
  assign o1 = (i2[i2[1:0] +: 28] < (i1 <<< r2[3:0]));
  assign o2 = 8'h1d;
  wire [199:0] w2 = (i1 << i0);
  assign o3 = ($countones((64'h8000000000000000 ? i3 : i0)) >= ((i1 >> i2[3:0]) == i4[9:9]));
  assign o4 = (-{(r1[r1[1:0] +: 4] & r0[3:0]), (i2 << 3)});
  wire [199:0] w4 = ((~&(64'h1)) + (i3[25:0] == r2));
  always_ff @(posedge clk) begin
    case (w2[6:0]) 0: r0 <= (i0 >>> 3); 1, 2: r0 <= i3[i4[6:0] +: 25]; 3'sh1: r0 <= {i1}; default: r0 <= (i3[i1[3:0] +: 25] || w4); endcase
    if ({r3}) r1 <= (~^((r0[2] % 4))); else r1 <= (w4 == i0);
    case (r1[4:0]) 0: r2 <= ((r3[4:1] << 3) != {i3, 32'h1, i2}); 1, 2: r2 <= $unsigned($countones(64'sh8000000000000000)); 3'sh7: r2 <= (8'h1 | i1); default: r2 <= (~i3); endcase
    r3 <= ($unsigned((i3 ? r1 : w4)) << 64);
  end
  always_comb begin logic [39:0] v; v = ($countones(i2) << 32); for (int k=0;k<4;k++) if (f0(i3[65:62], r1)) v = v + (^(i3)); else v[29] = 4'(i3); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
