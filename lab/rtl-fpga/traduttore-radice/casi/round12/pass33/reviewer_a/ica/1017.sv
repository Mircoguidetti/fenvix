module t(input clk, input signed [39:0] i0, input signed [3:0] i1, input signed [3:0] i2, input [3:0] i3, input [39:0] i4, output signed [3:0] o0, output [3:0] o1, output signed [199:0] o2, output signed [31:0] o3, output [3:0] o4, output logic [7:0] c0, output [199:0] qr0, output [199:0] qr1, output [31:0] qr2, output [199:0] qr3);
  logic [199:0] r0;
  logic [199:0] r1;
  logic signed [31:0] r2;
  logic [199:0] r3;
  function automatic signed [31:0] f0(input signed [3:0] x, input [3:0] y); f0 = ((x[x[1:0] +: 1] <<< y) + (8'h0 || x[1])); endfunction
  function automatic [7:0] f1(input [39:0] x, input [3:0] y); f1 = {x, y, y[1:0]}; if ((y[y[0:0] +: 2] ~^ x)) f1 = f1 ^ (~x); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (x / 5); endfunction
  assign o0 = ($countones(signed'(40'hffffffffff)) ? i3 : (i2 ^ 40'(r1)));
  assign o1 = 4'((4'(i4[r0[3:0] +: 22]) < (32'h98312961 >> r2[4:0])));
  wire [3:0] w1 = ((i1 + 64'hffffffffffffffff) <= (~^(i2)));
  assign o2 = r3;
  assign o3 = (((-r3[54:15]) >>> i1) | (r0[35:0] - (i0 > i4)));
  assign o4 = 4'sh0;
  always_ff @(posedge clk) begin
    case (r3[3:0]) 0: r0 <= $signed((i0[29] | i1)); 1, 2: r0 <= ((r1[4] ? i3 : 32'h0) >> 3); 3'sh7: r0 <= {r1}; default: r0 <= (&(r0)); endcase
    r1 <= (i0 ~^ w1); r1[i0[5:0] +: 93] <= (40'h5a364fe227 && {w1[2:0], r2[20], w1});
    case (r2[2:0]) 0: r2 <= (8'(32'sh80000000) >>> 33); 1, 2: r2 <= 4'($unsigned(i3[r1[0:0] +: 3])); 3'h5: r2 <= r0; default: r2 <= $countones(i3[r1[0:0] +: 3]); endcase
    case (i0[3:0]) 0: r3 <= {200'(i2), $unsigned(64'hac3d0a1ee2c44928)}; 1, 2: r3 <= (r2 ^ f1(r1[174], i1)); 3'sh0: r3 <= 40'(r2); default: r3 <= (i4 ~^ r2[21]); endcase
  end
  always_comb begin logic [7:0] v; v = {{i2[1:0]}, $unsigned(i3)}; for (int k=0;k<5;k++) if ((i4 * i3[1])) v = v + i4; else v[0] = (i0 << 31); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
