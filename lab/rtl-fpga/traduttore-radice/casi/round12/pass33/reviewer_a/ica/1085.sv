module t(input clk, input signed [127:0] i0, input signed [63:0] i1, input signed [0:0] i2, input [63:0] i3, input [94:0] i4, output signed [127:0] o0, output [30:0] o1, output signed [127:0] o2, output signed [63:0] o3, output signed [30:0] o4, output logic [129:0] c0, output [30:0] qr0, output [129:0] qr1, output [30:0] qr2, output [30:0] qr3);
  logic signed [30:0] r0;
  logic [129:0] r1;
  logic signed [30:0] r2;
  logic [30:0] r3;
  function automatic signed [127:0] f0(input [63:0] x, input signed [30:0] y); f0 = (x * (y / 4)); endfunction
  function automatic [63:0] f1(input signed [94:0] x, input signed [129:0] y); f1 = (x ^ {y, x[71:39]}); endfunction
  assign o0 = ((~{i2}) <<< r3[4:0]);
  wire signed [94:0] w0 = r1;
  assign o1 = {((i0 + i3) <<< r3[3:0])};
  wire [30:0] w1 = (signed'(i1) + (r0 || 31'h0));
  assign o2 = $signed(((i1[27:0] >= r2[13:0]) | f1(r1, w1[w0[1:0] +: 25])));
  wire signed [63:0] w2 = f0((~64'h528e84a36046ab2a), {2{r0}});
  assign o3 = $unsigned(((i2 * i1) * (w0[76:29] > r0[10:5])));
  assign o4 = ({(r2[6] || r2), signed'(r3), (r3 * r0)} - {4{(64'hd2f8a0ba119af677 ~^ r0)}});
  always_ff @(posedge clk) begin
    r0 <= (r3[0:0] * w1[8]);
    if ((r2 ^ r2[16:0])) r1 <= ((-w2) & (i4 ? r0 : w2)); else r1 <= (i0 >> 31);
    if ($unsigned(r3)) r2 <= (&((w1 == i3))); else r2 <= i3;
    case (w0[4:0]) 0: r3 <= ((i0[29] || w0) > (w1[w0[1:0] +: 25] < r3[i1[2:0] +: 20])); 1, 2: r3 <= signed'((64'shffffffffffffffff * i0)); 3'h0: r3 <= (r0 ^ r0[1]); default: r3 <= (-w2); endcase
  end
  always_comb begin logic [129:0] v; v = ((w1[16:5] * w1[w0[1:0] +: 28]) & (r0 || r2)); for (int k=0;k<4;k++) if ((i2 << 7)) v = v + {v[16:11], r2[r0[2:0] +: 18], i0}; else v[9] = (r3[15:0] + i0[18:9]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
