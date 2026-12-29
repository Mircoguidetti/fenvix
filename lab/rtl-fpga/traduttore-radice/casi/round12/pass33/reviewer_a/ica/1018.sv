module t(input clk, input [39:0] i0, input [7:0] i1, input signed [31:0] i2, input [7:0] i3, input signed [39:0] i4, output [31:0] o0, output signed [39:0] o1, output signed [199:0] o2, output [31:0] o3, output signed [199:0] o4, output logic [31:0] c0, output [3:0] qr0, output [39:0] qr1, output [7:0] qr2, output [39:0] qr3);
  logic [3:0] r0;
  logic [39:0] r1;
  logic signed [7:0] r2;
  logic signed [39:0] r3;
  function automatic [31:0] f0(input [39:0] x, input [199:0] y); f0 = 64'shffffffffffffffff; if ((y[197:0] ~^ x)) f0 = f0 ^ (x[15:0] != 8'sh80); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y[14:0] - 64'h1); endfunction
  function automatic signed [7:0] f1(input signed [31:0] x, input [3:0] y); f1 = (~(4'h4 && y[1:0])); endfunction
  assign o0 = ((~(r1[35:0] == r2)) ~^ ((r0[1] >= i2) - (i3[7:5] == i3)));
  wire [199:0] w0 = i1;
  assign o1 = (i4[34:0] & ({i2} ? $unsigned(i0[i2[3:0] +: 13]) : (8'haa & r3)));
  assign o2 = i3;
  wire [31:0] w2 = ({r2, r3, 8'shff} > (~64'h87d2f6e4a0ac9952));
  assign o3 = ({2{(8'sh80 >>> w2[6:0])}} >> 33);
  wire [7:0] w3 = ((w0 && i1) && signed'(r1));
  assign o4 = (((w2 << 32) <<< i4[4:0]) ? ($signed(i1[6:0]) >>> 32) : ((-i3[0:0]) == (i1 << i0[4:0])));
  always_ff @(posedge clk) begin
    case (i0[2:0]) 0: r0 <= {$countones(i4[15:0])}; 1, 2: r0 <= w2; 3'sh4: r0 <= (-i4); default: r0 <= (~i1); endcase
    if ({3{i0}}) r1 <= (4'hf & i3); else r1 <= (r3 < w2);
    r2 <= ((w3 >>> 3) | $unsigned(w3[3:0]));
    case (w0[6:0]) 0: r3 <= ((40'h0 >> 64) / 4); 1, 2: r3 <= {signed'(40'h8000000000)}; 3'sh4: r3 <= (i4 - i1); default: r3 <= (-w3); endcase
  end
  always_comb begin logic [31:0] v; v = w0; for (int k=0;k<5;k++) if ((64'h8000000000000000 >>> w2[4:0])) v = v + r3; else v[4] = 32'(i0); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
