module t(input clk, input [30:0] i0, input [30:0] i1, input signed [63:0] i2, input [63:0] i3, input [63:0] i4, output signed [30:0] o0, output signed [94:0] o1, output signed [30:0] o2, output [94:0] o3, output [0:0] o4, output logic [129:0] c0, output [30:0] qr0, output [129:0] qr1, output [129:0] qr2, output [63:0] qr3);
  logic [30:0] r0;
  logic [129:0] r1;
  logic signed [129:0] r2;
  logic signed [63:0] r3;
  function automatic signed [94:0] f0(input signed [127:0] x, input signed [129:0] y); f0 = 95'($unsigned(64'h54c51b90a4c79920)); endfunction
  function automatic [127:0] f1(input signed [129:0] x, input signed [63:0] y); f1 = $countones($countones(x)); endfunction
  assign o0 = (-((i0 && r3) * (~i3[35:0])));
  wire [63:0] w0 = {(i3 % 10), $unsigned(r0), (-r1)};
  assign o1 = {{1{$unsigned(i3[r3[4:0] +: 24])}}, (r2[31:0] >>> 3), (~{i2, i4})};
  assign o2 = (({w0[47], 64'hffffffffffffffff} % 4) >= r0);
  wire [129:0] w2 = (|((i0[29:0] && r0[1])));
  assign o3 = {signed'((1'sh1 - i4)), {signed'(i3), (i4 | i3), (!(i1[2:0]))}};
  wire signed [30:0] w3 = ((i4[50:31] || 1'sh1) >>> 32);
  assign o4 = {3{(130'(w0[50]) | {r1})}};
  always_ff @(posedge clk) begin
    case (r1[2:0]) 0: r0 <= ((~i3) ^ f1(i2, i1)); 1, 2: r0 <= ((31'h7fffffff << 33) >> 3); 3'h7: r0 <= (w0[i3[4:0] +: 9] * r0[24]); default: r0 <= (w2 & i1[14:12]); endcase
    if (64'(r0)) r1 <= f1({4{i1}}, $countones(w2)); else r1 <= (r1 || w2);
    r2 <= $signed(64'sh8000000000000000); r2[i0[4:0] +: 87] <= w3;
    if ((-r1[100:0])) r3 <= i4[39:0]; else r3 <= (i1 | w0);
  end
  always_comb begin logic [129:0] v; v = ((&(r1)) <= $unsigned(64'hdfead14fdbf22d9)); for (int k=0;k<4;k++) if ((r1 >>> r3[6:0])) v = v + (i1[w0[3:0] +: 9] + v[67:0]); else v[6] = (-i4[41:10]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
