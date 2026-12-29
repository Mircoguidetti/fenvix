module t(input clk, input signed [0:0] i0, input signed [0:0] i1, input [63:0] i2, input [30:0] i3, input [127:0] i4, output signed [127:0] o0, output [129:0] o1, output [127:0] o2, output [94:0] o3, output signed [0:0] o4, output logic [63:0] c0, output [63:0] qr0, output [63:0] qr1, output [30:0] qr2, output [94:0] qr3);
  logic signed [63:0] r0;
  logic [63:0] r1;
  logic signed [30:0] r2;
  logic [94:0] r3;
  function automatic [94:0] f0(input [129:0] x, input [129:0] y); f0 = (y[x[5:0] +: 25] ~^ y[x[6:0] +: 1]); if ({31'sh7fffffff}) f0 = f0 ^ (64'h3685ef8c7f222931 | 64'hffffffffffffffff); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (64'h513513846af18430 >>> y[4:0]); endfunction
  function automatic [94:0] f1(input signed [127:0] x, input [30:0] y); f1 = (x[x[5:0] +: 26] ~^ y[19:7]); if ({x[66:64], x}) f1 = f1 ^ (-64'shffffffffffffffff); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + 64'(x); endfunction
  assign o0 = {1{{(~i3), (~|(i3[1:1])), (&(i4[i1 +: 11]))}}};
  wire [94:0] w0 = ((i2 >> i4[2:0]) % 5);
  assign o1 = ($unsigned(r2[9:4]) - {(i0 ? r1 : 64'h8000000000000000), (-i0)});
  assign o2 = {i4[r3[5:0] +: 11], {(r1 ? r3 : w0), (r1 * i0)}, ((i3[9:5] | r1) | $unsigned(i4))};
  wire [94:0] w2 = ((i2 ? r1 : i4) != (r3 <= i0));
  assign o3 = f0({2{(i4 < i2)}}, (r1 == (~1'h1)));
  assign o4 = {((r1 + i1) ^ (r1 | w2[i0 +: 26])), (r1[31:13] | (r1[15:10] << 31)), ((64'h3b5b5547a2465831 ? 64'h8000000000000000 : i4) && (r3 ~^ r1))};
  always_ff @(posedge clk) begin
    r0 <= $signed(r1[47:26]); r0[r3[4:0] +: 6] <= ((i0 >>> 7) & (i1 || i4));
    case (r2[6:0]) 0: r1 <= $signed((r2[10] && i3[6])); 1, 2: r1 <= {(w0[50:0] ^ 64'h6ed6d38966802e4b), (r0 == i0), (31'h2b1acbac ^ i0)}; 3'h7: r1 <= (i0 - 64'sh1); default: r1 <= (w0[65] + i0); endcase
    r2 <= (&(i1)); r2[i3[3:0] +: 7] <= {(r1[i1 +: 20] >= r3), (~w2)};
    if ($signed(r1)) r3 <= {3{(r1 <= r0[17])}}; else r3 <= (i2 >>> 1);
  end
  always_comb begin logic [63:0] v; v = (r1 != w0); for (int k=0;k<5;k++) if (f0(64'h8000000000000000, i3)) v = v + (i4 + i1); else v[45] = $unsigned(r2); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
