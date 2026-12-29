module t(input clk, input [0:0] i0, input signed [7:0] i1, input [7:0] i2, input [7:0] i3, input [12:0] i4, output signed [2:0] o0, output [7:0] o1, output signed [12:0] o2, output [31:0] o3, output [12:0] o4, output logic [0:0] c0, output [0:0] qr0, output [2:0] qr1, output [2:0] qr2, output [31:0] qr3);
  logic [0:0] r0;
  logic signed [2:0] r1;
  logic signed [2:0] r2;
  logic signed [31:0] r3;
  function automatic [12:0] f0(input [2:0] x, input signed [31:0] y); f0 = y; endfunction
  function automatic [31:0] f1(input signed [2:0] x, input signed [7:0] y); f1 = ((y[2:0] << 1) >>> y[4:0]); endfunction
  assign o0 = {1{i3[1:0]}};
  wire [7:0] w0 = {4{$unsigned(i2[r1[1:0] +: 3])}};
  assign o1 = ({{r0, r2, i2[6:1]}, (i0 | i4[11:0])} ~^ {3{(r0 != r0)}});
  wire [12:0] w1 = ((i1 >> 7) << 31);
  assign o2 = (((i2 | r1[2]) ? {i2[5:3], 1'h0, r2[i4[0:0] +: 2]} : (~|(r1))) | r0);
  wire [12:0] w2 = (w1[1:0] > (r0 % 10));
  assign o3 = f0((-(1'h1 && w2)), {(r2[1:0] ? r2[2] : r0), (32'h93d6f58a || r2)});
  wire signed [7:0] w3 = 8'((~i2));
  assign o4 = ({1{(r3 + w1)}} >> 32);
  always_ff @(posedge clk) begin
    case (r2) 0: r0 <= f1((w1 >>> w0[6:0]), signed'(r1)); 1, 2: r0 <= (i0 | (r2 * i4[r0 +: 5])); 3'sh1: r0 <= w1[3:0]; default: r0 <= (i2 ? i4[i4[2:0] +: 6] : 13'h1b7c); endcase
    if ((r0 >> 3)) r1 <= (&((i2 % 7))); else r1 <= (i1[i4[0:0] +: 7] % 4);
    case (i3[2:0]) 0: r2 <= $unsigned((-i0)); 1, 2: r2 <= (!((i1 != 8'sh1))); 3'h1: r2 <= (r1 != i1[2:0]); default: r2 <= (r2 ~^ r3); endcase
    if ((~|(w2[5:0]))) r3 <= ((3'h0 * i1[0:0]) > (w1[10:8] % 3)); else r3 <= (w2 + r1);
  end
  always_comb begin logic [0:0] v; v = f1($signed(32'h1), r2); for (int k=0;k<2;k++) if (f1(1'h1, r3[6:0])) v = v + (13'h1923 + i4); else v[0] = $signed(i0); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
