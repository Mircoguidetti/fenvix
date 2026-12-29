module t(input clk, input signed [63:0] i0, input signed [15:0] i1, input signed [63:0] i2, input [32:0] i3, input [63:0] i4, output [32:0] o0, output [64:0] o1, output signed [32:0] o2, output [6:0] o3, output [6:0] o4, output logic [63:0] c0, output [63:0] qr0, output [64:0] qr1, output [6:0] qr2, output [6:0] qr3);
  logic [63:0] r0;
  logic [64:0] r1;
  logic signed [6:0] r2;
  logic [6:0] r3;
  function automatic signed [6:0] f0(input signed [6:0] x, input signed [64:0] y); f0 = {64'(x), (~y), {1{x}}}; endfunction
  function automatic signed [6:0] f1(input signed [32:0] x, input [6:0] y); f1 = (x / 7); if (16'(x[20])) f1 = f1 ^ (x + y); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (y[0:0] ^ 64'h80a68c85bcb6fc2f); endfunction
  assign o0 = (({r0, i3} - (r3 / 3)) + (|($signed(r2))));
  wire signed [64:0] w0 = {{4{r0[38:0]}}};
  assign o1 = signed'((f1(i1[7:2], r3) >= (i1 ? r3[2] : w0)));
  wire [64:0] w1 = ((i4[3] >> 64) - (33'h100000000 < i3));
  assign o2 = r2;
  wire signed [32:0] w2 = {(i1[3] >> 64)};
  assign o3 = $unsigned(((i3 < i0) & {i1[5], r0}));
  wire signed [63:0] w3 = r0;
  assign o4 = $signed((64'h0 && (r2 <= w2[10:6])));
  always_ff @(posedge clk) begin
    if ($signed(i4)) r0 <= {(w0 | r0), (i4 / 4), (i2[w2[4:0] +: 32] == 16'h5024)}; else r0 <= (r0 >= r0);
    if ((i4[10:0] + 64'shffffffffffffffff)) r1 <= {(i1 & 33'h1ffffffff)}; else r1 <= r1;
    r2 <= (i1 >>> i1[3:0]); r2[r1[0:0] +: 5] <= ({1{r1}} <= 64'h1);
    case (r0[6:0]) 0: r3 <= ($unsigned(w0) << r0[3:0]); 1, 2: r3 <= ((r3 - i1[8]) + i2); 3'h7: r3 <= $unsigned(i3); default: r3 <= {7'h4e}; endcase
  end
  always_comb begin logic [63:0] v; v = ({i4[32:0]} + (i4 ? 64'sh5b8cf064e1f4a6d1 : 64'sh8000000000000000)); for (int k=0;k<2;k++) if ((r2 | r2[6:0])) v = v + 7'sh1; else v[31] = (-w0); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
