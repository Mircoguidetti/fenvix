module t(input clk, input signed [2:0] i0, input signed [12:0] i1, input [12:0] i2, input signed [2:0] i3, input [12:0] i4, output [2:0] o0, output signed [12:0] o1, output [12:0] o2, output [31:0] o3, output [2:0] o4, output logic [31:0] c0, output [31:0] qr0, output [31:0] qr1, output [7:0] qr2, output [7:0] qr3);
  logic [31:0] r0;
  logic signed [31:0] r1;
  logic signed [7:0] r2;
  logic [7:0] r3;
  function automatic [0:0] f0(input signed [0:0] x, input signed [0:0] y); f0 = signed'(3'h7); if ((~^(8'hff))) f0 = f0 ^ {3{y}}; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y + x); endfunction
  function automatic [31:0] f1(input signed [31:0] x, input [12:0] y); f1 = (y[8] & (-y)); endfunction
  assign o0 = (r3 >> 3);
  wire [2:0] w0 = {i4, (i2 * r0)};
  assign o1 = {2{($signed(i4) == (8'hff | r2[7:0]))}};
  assign o2 = f0({4{(8'h56 > r3[6])}}, ((i0[i2[0:0] +: 1] | i0[i3[0:0] +: 1]) >> 64));
  wire [12:0] w2 = ((~r0) && (i0[0:0] ^ r1));
  assign o3 = ({(w0 | r2[5:0]), (r0[i2[3:0] +: 14] | w2[9:3]), (r1 & r1[17:13])} > ($unsigned(r2) != (i3 || i0)));
  wire [31:0] w3 = (-(^(i4[8])));
  assign o4 = ((~&(8'h0)) > 8'((-w0[0:0])));
  always_ff @(posedge clk) begin
    r0 <= (r3[2] || i1[6]); r0[i2[3:0] +: 15] <= ((-i4[11:8]) >> i0);
    r1 <= 3'((signed'(13'h1000) && (w3 || r3)));
    case (r0[4:0]) 0: r2 <= (13'hcba & (3'h0 ~^ i2)); 1, 2: r2 <= signed'({i1, 32'sh8a724805}); 3'h0: r2 <= {i3[r0[0:0] +: 1], i1[i1[0:0] +: 12], 1'h0}; default: r2 <= (i4 - w3); endcase
    r3 <= (((i4[r1[1:0] +: 7] | i3) | i2) >> 7);
  end
  always_comb begin logic [31:0] v; v = i1; for (int k=0;k<4;k++) if ((i2[12:0] + r3)) v = v + (^(32'h0)); else v[6] = $signed(w0); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
