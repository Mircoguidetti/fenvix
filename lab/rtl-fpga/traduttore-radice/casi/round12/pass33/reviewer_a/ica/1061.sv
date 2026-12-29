module t(input clk, input signed [63:0] i0, input signed [94:0] i1, input signed [0:0] i2, input [30:0] i3, input [63:0] i4, output [0:0] o0, output [127:0] o1, output signed [0:0] o2, output [30:0] o3, output signed [129:0] o4, output logic [129:0] c0, output [94:0] qr0, output [63:0] qr1, output [94:0] qr2, output [63:0] qr3);
  logic signed [94:0] r0;
  logic signed [63:0] r1;
  logic [94:0] r2;
  logic [63:0] r3;
  function automatic signed [94:0] f0(input [0:0] x, input [94:0] y); f0 = (x >>> 31); if ((x & y[y[5:0] +: 10])) f0 = f0 ^ (^(1'h0)); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + $unsigned(y); endfunction
  function automatic signed [129:0] f1(input signed [94:0] x, input signed [129:0] y); f1 = {y}; endfunction
  assign o0 = f1($unsigned((r1 <= i0)), f1((r1[7:0] | r3[r3[4:0] +: 6]), (i1 ? i3 : i3)));
  wire [94:0] w0 = (~(r2 <<< r3[6:0]));
  assign o1 = (i0 & $signed(f0(i2, i0)));
  assign o2 = (128'($signed(31'h1)) ^ $unsigned(f1(r1[62:5], 64'hdede7e1394c091bc)));
  wire [127:0] w2 = (signed'(i4) << r0[6:0]);
  assign o3 = {((i0 < w0) & {4{64'h1}}), (130'(64'hffffffffffffffff) ~^ (-r0))};
  assign o4 = i2;
  wire [0:0] w4 = $signed((r1 ~^ 64'h0));
  always_ff @(posedge clk) begin
    case (w2[4:0]) 0: r0 <= 130'(64'h6d4de072006f89d5); 1, 2: r0 <= ((i3[24] ^ r1) ? (i0 >= i4[r0[4:0] +: 2]) : (~r2[70:0])); 3'h6: r0 <= (r0 || r1[12]); default: r0 <= (r1 ? i0[50] : r0[90:89]); endcase
    r1 <= {1{r2[4:3]}}; r1[i3[3:0] +: 36] <= ((w4 & r1[29]) + (i1[72:51] | i4));
    if ({w2[116]}) r2 <= ((i3 << 3) || (i0[32:8] >>> 3)); else r2 <= (1'h1 != i4[27:0]);
    if ((i2 && i4[i0[4:0] +: 8])) r3 <= {(-r1), (-64'hffffffffffffffff), (i4 ? r2 : r1)}; else r3 <= (-1'h1);
  end
  always_comb begin logic [129:0] v; v = (i1[r3[5:0] +: 26] & (i0[18] - i4)); for (int k=0;k<3;k++) if ((r0[31:5] >> 31)) v = v + v; else v[95] = {i2, i3}; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
