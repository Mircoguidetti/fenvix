module t(input clk, input [63:0] i0, input signed [129:0] i1, input signed [129:0] i2, input [94:0] i3, input [0:0] i4, output [0:0] o0, output signed [94:0] o1, output [63:0] o2, output [129:0] o3, output [94:0] o4, output logic [0:0] c0, output [94:0] qr0, output [30:0] qr1, output [129:0] qr2, output [0:0] qr3);
  logic signed [94:0] r0;
  logic signed [30:0] r1;
  logic [129:0] r2;
  logic signed [0:0] r3;
  function automatic [129:0] f0(input signed [127:0] x, input [63:0] y); f0 = ($unsigned(x) * (x ~^ y)); endfunction
  function automatic [63:0] f1(input [30:0] x, input [94:0] y); f1 = 128'((x == y)); endfunction
  assign o0 = (((64'h0 % 7) & (r0 >> 32)) % 5);
  wire [63:0] w0 = (i1 ~^ $unsigned(r1));
  assign o1 = (i1 | ((r0 - r2) >>> 7));
  wire signed [94:0] w1 = $signed(r3);
  assign o2 = ({2{(i0 % 7)}} * i2[r0[5:0] +: 27]);
  wire [63:0] w2 = f0((w1[53] > i1[111]), (64'h8000000000000000 % 4));
  assign o3 = ((r0[r2[5:0] +: 23] <= (1'h1 != i1)) ? ((i1[112:0] * r1) << i4) : ($unsigned(i2) != {64'h8000000000000000, w0[5]}));
  wire [94:0] w3 = ((w1 >> w2[4:0]) & (~&(r0[10:0])));
  assign o4 = $signed(((~r2) * (r0 * w1[45])));
  always_ff @(posedge clk) begin
    r0 <= (r3 ? r2[76:58] : i3); r0[r0[5:0] +: 19] <= $countones({2{r0}});
    case (i4) 0: r1 <= ((-64'sh0) | {3{i4}}); 1, 2: r1 <= w2[33]; 3'h7: r1 <= (31'h7b451a6b >> i4); default: r1 <= (w1[63:0] | r2); endcase
    case (r0[2:0]) 0: r2 <= {2{$signed(31'sh2450e6e4)}}; 1, 2: r2 <= ((w0 ^ i4) ~^ (r2 % 7)); 3'h4: r2 <= (i1 ? 31'h40000000 : 31'sh0); default: r2 <= (i4 & w0); endcase
    r3 <= {((~|(r2)) >> 32), {2{(~i3[82:0])}}, 1'($signed(64'h8000000000000000))};
  end
  always_comb begin logic [0:0] v; v = (~(64'sh0 - w1)); for (int k=0;k<4;k++) if ((i2[i4 +: 3] & w3)) v = v + f1(r2[116:0], i0); else v[0] = (r0 << 32); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
