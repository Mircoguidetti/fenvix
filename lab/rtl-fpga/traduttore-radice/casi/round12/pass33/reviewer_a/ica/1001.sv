module t(input clk, input [2:0] i0, input [0:0] i1, input [12:0] i2, input [12:0] i3, input [31:0] i4, output [7:0] o0, output signed [0:0] o1, output [0:0] o2, output [12:0] o3, output [7:0] o4, output logic [12:0] c0, output [12:0] qr0, output [2:0] qr1, output [0:0] qr2, output [12:0] qr3);
  logic [12:0] r0;
  logic [2:0] r1;
  logic signed [0:0] r2;
  logic [12:0] r3;
  function automatic [31:0] f0(input [31:0] x, input [2:0] y); f0 = y; if (y) f0 = f0 ^ y[1:0]; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + x[21]; endfunction
  function automatic [2:0] f1(input [2:0] x, input signed [0:0] y); f1 = $countones(x); if ($unsigned(x)) f1 = f1 ^ (&(x[x[0:0] +: 1])); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (y + 8'sh80); endfunction
  assign o0 = $signed(({i1} >> i4[4:0]));
  wire [0:0] w0 = ((i1 << 32) | $unsigned(r2));
  assign o1 = (-((3'h5 | 32'hffffffff) % 5));
  assign o2 = (((&(r1)) <= signed'(r3)) ? $signed((~r3[i4[2:0] +: 1])) : (32'(w0) & $signed(8'hbb)));
  wire [7:0] w2 = (-f1(i1, w0));
  assign o3 = ((&((w0 >> 64))) << i0);
  wire [0:0] w3 = ({1{i2[i1 +: 10]}} + (r2 * i2));
  assign o4 = ({(i3 != r3[1:0]), (32'sh0 >>> 31), $unsigned(r2)} % 5);
  always_ff @(posedge clk) begin
    if ((i3 || r3[i1 +: 3])) r0 <= $signed({8'she7, i4, i1}); else r0 <= (32'h80000000 == w3);
    r1 <= (((i3 >= r1) % 5) % 5);
    r2 <= $signed(13'h1fff); r2[0 +: 1] <= $unsigned((3'sh7 >> r2));
    case (i1) 0: r3 <= ($signed(i1) == (i2[5] | i1)); 1, 2: r3 <= {1{(~3'sh4)}}; 3'h4: r3 <= (8'sh80 >> i2[4:0]); default: r3 <= (i1 ? r3[10] : w3); endcase
  end
  always_comb begin logic [12:0] v; v = ($unsigned(r3[9]) % 5); for (int k=0;k<5;k++) if ((r1[0] == 3'h5)) v = v + (w3 || w3); else v[10] = i3; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
