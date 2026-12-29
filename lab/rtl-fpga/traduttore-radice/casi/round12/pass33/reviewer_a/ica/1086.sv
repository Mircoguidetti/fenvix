module t(input clk, input [31:0] i0, input [39:0] i1, input [31:0] i2, input [7:0] i3, input [31:0] i4, output signed [3:0] o0, output [3:0] o1, output signed [3:0] o2, output signed [31:0] o3, output signed [3:0] o4, output logic [3:0] c0, output [39:0] qr0, output [3:0] qr1, output [7:0] qr2, output [199:0] qr3);
  logic signed [39:0] r0;
  logic signed [3:0] r1;
  logic [7:0] r2;
  logic signed [199:0] r3;
  function automatic [3:0] f0(input signed [39:0] x, input signed [39:0] y); f0 = y; endfunction
  function automatic [39:0] f1(input signed [3:0] x, input [31:0] y); f1 = (~&(x[1])); endfunction
  assign o0 = 40'((~(i3[3:0] & r2[4:0])));
  assign o1 = (200'((r0[1:0] ? i0 : i1)) * (-(8'h68 ? r0 : 8'sh0)));
  wire [7:0] w1 = ((i0 != i4) / 3);
  assign o2 = (r1 + ((r3 | w1[6:0]) >>> 3));
  wire signed [39:0] w2 = (~$signed(8'h80));
  assign o3 = ((~&((~^(i4)))) * $unsigned((i2 && i3[6])));
  wire [199:0] w3 = (8'(i0[i0[3:0] +: 7]) + signed'(64'sh84ad5ee3e234ddc6));
  assign o4 = (~r2);
  wire signed [199:0] w4 = (32'(w1[5]) > {r2[r1[1:0] +: 3]});
  always_ff @(posedge clk) begin
    if ((w1 <= w4)) r0 <= r0; else r0 <= i0;
    case (r3[4:0]) 0: r1 <= 200'((w2[30:0] - i2[12])); 1, 2: r1 <= ((64'h3e5d45ff8828c541 >= i4) | (w3[72:68] >> 7)); 3'h7: r1 <= (40'sh3be787281b && r2); default: r1 <= (r2 + 4'hf); endcase
    case (r2[6:0]) 0: r2 <= $countones((i0 >= r3)); 1, 2: r2 <= ((w1 & r1[2:1]) + i3[w3[1:0] +: 3]); 3'h1: r2 <= (w1 / 10); default: r2 <= $signed(w2); endcase
    if (signed'(i3[6:6])) r3 <= i1; else r3 <= r0;
  end
  always_comb begin logic [3:0] v; v = $unsigned($unsigned(r2[r1[1:0] +: 4])); for (int k=0;k<2;k++) if ((i0 - 64'sh1)) v = v + $unsigned(w2); else v[2] = (r3[r3[6:0] +: 32] >> 3); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
