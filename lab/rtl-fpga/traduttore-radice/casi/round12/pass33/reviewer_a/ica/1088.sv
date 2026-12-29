module t(input clk, input [31:0] i0, input signed [7:0] i1, input signed [31:0] i2, input [31:0] i3, input signed [31:0] i4, output signed [31:0] o0, output [199:0] o1, output signed [7:0] o2, output [199:0] o3, output [31:0] o4, output logic [3:0] c0, output [7:0] qr0, output [3:0] qr1, output [39:0] qr2, output [39:0] qr3);
  logic [7:0] r0;
  logic signed [3:0] r1;
  logic signed [39:0] r2;
  logic signed [39:0] r3;
  function automatic [7:0] f0(input signed [39:0] x, input signed [199:0] y); f0 = {x}; if ({y, y}) f0 = f0 ^ {x[x[3:0] +: 10], x, y[x[6:0] +: 16]}; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (x[35] | x); endfunction
  function automatic [3:0] f1(input [7:0] x, input signed [7:0] y); f1 = (y - y[7:7]); if ({8'h3c}) f1 = f1 ^ 32'hffffffff; for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (|(y[x[0:0] +: 6])); endfunction
  assign o0 = i4[1];
  wire [39:0] w0 = {(i2 ~^ r2), 4'(i2), 32'(i0[30])};
  assign o1 = (r1 >> i1[2:0]);
  wire [31:0] w1 = 32'({w0, i0, r2});
  assign o2 = (((r1 & i3) > 4'(r2)) + (r2[35:7] >> r0[3:0]));
  assign o3 = (|(({i3[4:2]} + (~r1))));
  assign o4 = (-$countones($signed(r2)));
  always_ff @(posedge clk) begin
    r0 <= (~(~(r3 == r3)));
    r1 <= (r3 - i2[w1[3:0] +: 11]); r1[0 +: 4] <= f1((r2[r1[2:0] +: 30] < i0), (i0 >>> 7));
    case (r1) 0: r2 <= $signed((i3[2:1] && 64'h1)); 1, 2: r2 <= ((~^(i1)) | $signed(i4)); 3'h1: r2 <= (64'hffffffffffffffff % 10); default: r2 <= (i4 / 10); endcase
    r3 <= $unsigned(r2);
  end
  always_comb begin logic [3:0] v; v = (|((i2 < 4'shf))); for (int k=0;k<2;k++) if ((~32'shffffffff)) v = v + i4; else v[1] = 40'(40'h8000000000); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
