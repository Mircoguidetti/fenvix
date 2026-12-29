module t(input clk, input [12:0] i0, input [7:0] i1, input signed [31:0] i2, input signed [31:0] i3, input signed [7:0] i4, output signed [7:0] o0, output [12:0] o1, output [12:0] o2, output signed [0:0] o3, output [31:0] o4, output logic [0:0] c0, output [0:0] qr0, output [2:0] qr1, output [0:0] qr2, output [12:0] qr3);
  logic [0:0] r0;
  logic [2:0] r1;
  logic [0:0] r2;
  logic [12:0] r3;
  function automatic signed [31:0] f0(input [31:0] x, input [7:0] y); f0 = ((8'h0 & x) || (x ^ 13'h0)); endfunction
  function automatic [31:0] f1(input [2:0] x, input signed [7:0] y); f1 = (13'h325 != $countones(y[6:3])); endfunction
  assign o0 = (3'((~r0)) | ((~r3) + (-r1)));
  assign o1 = i2;
  wire signed [7:0] w1 = $countones((i3[10:1] ^ r0));
  assign o2 = (&(((r2 ? i4 : i3) <<< r1)));
  wire [0:0] w2 = {4{(i4 & 3'sh1)}};
  assign o3 = ((i4 + (~&(i1[7:6]))) >> 33);
  assign o4 = (-(~^((13'h59b <= i3))));
  wire [31:0] w4 = ((8'h1 - i4) << 1);
  always_ff @(posedge clk) begin
    r0 <= (i3 & i3); r0[0 +: 1] <= ((r2 ~^ i0[11:0]) ~^ $unsigned(w4));
    r1 <= (-((r0 >> w4[6:0]) || (w4[i2[3:0] +: 11] << i1[2:0])));
    case (i2[4:0]) 0: r2 <= ((w2 ~^ r0) <= (32'h6ab5d689 ~^ r3[4:1])); 1, 2: r2 <= ((~w4) >> 7); 3'h2: r2 <= {1'h1, r0, i0}; default: r2 <= w4; endcase
    r3 <= $signed(((i4 - 13'h0) <<< i2[3:0]));
  end
  always_comb begin logic [0:0] v; v = 3'h7; for (int k=0;k<5;k++) if ((r2 <= i2)) v = v + (i1 ~^ r0); else v[0] = (r1[0] - i0); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
