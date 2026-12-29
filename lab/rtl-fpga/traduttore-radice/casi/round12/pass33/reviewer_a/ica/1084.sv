module t(input clk, input [12:0] i0, input [12:0] i1, input [31:0] i2, input [0:0] i3, input [31:0] i4, output [12:0] o0, output [12:0] o1, output [2:0] o2, output [0:0] o3, output [31:0] o4, output logic [12:0] c0, output [12:0] qr0, output [31:0] qr1, output [7:0] qr2, output [2:0] qr3);
  logic signed [12:0] r0;
  logic [31:0] r1;
  logic [7:0] r2;
  logic [2:0] r3;
  function automatic [7:0] f0(input [7:0] x, input [0:0] y); f0 = (|((y ~^ y))); endfunction
  function automatic signed [12:0] f1(input [0:0] x, input signed [31:0] y); f1 = x; if ($unsigned(x)) f1 = f1 ^ (x - y); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (x >>> 64); endfunction
  assign o0 = ((~(r0 - r2)) ^ {r3});
  assign o1 = (f1(f1(i1, i0), i2) && (~(-r1)));
  wire signed [0:0] w1 = (~(-r1));
  assign o2 = i0;
  wire signed [2:0] w2 = r0[4];
  assign o3 = ((~i4[6]) >> i1[4:0]);
  assign o4 = ($unsigned(r3) <= 13'h0);
  always_ff @(posedge clk) begin
    case (i1[3:0]) 0: r0 <= ((~13'h16e7) == $unsigned(r3)); 1, 2: r0 <= $signed(1'h1); 3'h1: r0 <= (r1 ? i1 : w1); default: r0 <= (i3 ^ w1); endcase
    if (8'sh80) r1 <= ((w2 < i3) * (13'h1092 == i2[9])); else r1 <= (i0[10:1] * w2);
    r2 <= $signed(((i1[4] % 4) - $signed(r2)));
    if (r2) r3 <= signed'({w1, r3}); else r3 <= $unsigned(32'h3cfdf294);
  end
  always_comb begin logic [12:0] v; v = 3'(i3); for (int k=0;k<5;k++) if ((r1 - r2)) v = v + {i1[w1 +: 7], v[w2[0:0] +: 11], v[r3[1:0] +: 8]}; else v[7] = i2; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
