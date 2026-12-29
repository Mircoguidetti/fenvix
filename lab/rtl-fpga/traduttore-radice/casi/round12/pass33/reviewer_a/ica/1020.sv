module t(input clk, input [0:0] i0, input [12:0] i1, input [7:0] i2, input signed [31:0] i3, input [12:0] i4, output [31:0] o0, output [7:0] o1, output [12:0] o2, output signed [12:0] o3, output signed [2:0] o4, output logic [2:0] c0, output [7:0] qr0, output [12:0] qr1, output [2:0] qr2, output [12:0] qr3);
  logic [7:0] r0;
  logic signed [12:0] r1;
  logic signed [2:0] r2;
  logic signed [12:0] r3;
  function automatic [12:0] f0(input [31:0] x, input signed [0:0] y); f0 = (x[7] & y); if ((x & y)) f0 = f0 ^ (y | x[x[2:0] +: 22]); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + 32'h29a11f8b; endfunction
  function automatic signed [31:0] f1(input [2:0] x, input [7:0] y); f1 = (~(8'sh80 <<< y[4:0])); endfunction
  assign o0 = ((~i1) <= ($unsigned(i0) & (r3[2:0] + r3[4:1])));
  wire [0:0] w0 = f0((3'sh4 & 3'h2), (r1[0:0] << 31));
  assign o1 = {1{(f1(i3, r1[3:0]) ~^ {i3[r2[2:0] +: 23]})}};
  wire [31:0] w1 = (signed'(1'h0) * {3{i0}});
  assign o2 = $countones(signed'((i3 || i4)));
  assign o3 = (((8'ha != i2) >= {i0, r2, i1}) * ((w1[i3[3:0] +: 11] * r3) > (r1 * 3'h4)));
  wire signed [0:0] w3 = ((i1 ~^ r3) << 3);
  assign o4 = $countones(((i3 > 13'sh7c4) ? (-i1) : (w3 % 5)));
  wire signed [2:0] w4 = ({i2[0:0]} != (w1 - 8'sh0));
  always_ff @(posedge clk) begin
    if ((w1[9:0] ^ w1[24:24])) r0 <= (~&((i4 ? 8'sh81 : w1))); else r0 <= 32'(i1);
    r1 <= w3; r1[r3[2:0] +: 2] <= 3'sh4;
    if ((i4[7:0] == r2)) r2 <= 13'h28; else r2 <= {r1[11:0], r3[7], i0};
    case (i1[6:0]) 0: r3 <= ((r2 >>> 31) ? {r2, i3[10:8], i0} : w0); 1, 2: r3 <= $signed($countones(w3)); 3'h1: r3 <= (i2[0] << 32); default: r3 <= (r1 ^ w1[18:1]); endcase
  end
  always_comb begin logic [2:0] v; v = ($countones(w4) % 7); for (int k=0;k<5;k++) if ((w3 ? w3 : i1[5:0])) v = v + (i1 & r0); else v[2] = w1[19]; c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
