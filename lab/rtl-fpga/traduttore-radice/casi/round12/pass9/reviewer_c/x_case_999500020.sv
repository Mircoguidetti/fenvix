// piece gcase
module case_999500020_u0(input clk, input hi, input [3:0] k, input [16:0] a, output [33:0] o);
  wire [63:0] s; assign s = {64{1'b0}} | (64'(k) << 14) | (hi ? 64'hc5b2b3d673f93a38 & ~(64'd15 << 14) : 64'd0);
  logic [16:0] q0;
  always_ff @(posedge clk) unique casex (s)  64'b0?00?0z00000z0?0?0x000000000zz0x000z000?0z00?010z1?000z000z00?00, 64'b?00101xz11?000z0000?01z11001z010?0?x0001?111?000001x00xz?11zz?1?: q0<= 17'h1f5f3; 64'bz11xz0111111x111101000xxz??0110101?z0011??0z0x1zx001111x10?101x1: ; default: q0<= 17'h1c43b; endcase
  logic [16:0] q1;
  always_comb begin q1 = a; unique0 case (s) inside  64'b0000000000000000000000000000000000000000000000100000000000000000, 64'b0000000000000000000000000000000000000000000000111000000000000000: q1= 17'hfaaf; 64'bz0z01z1?001111011011011z01101110zz0110110??z0?001z?1z?1zz11?0?10, 64'b0000000000000000000000000000000000000000000000101000000000000000: q1= 17'h1705a; 64'b?0?z0?0zzz000000?0000000000000000zz000000000?z1?1z?0?zz0??0z0?00: q1= 17'h16fa3; 64'bz000zz??0000000z00zz?z0??zz0?z00z00?000000000001000z00000??0??0z: q1= 17'hb388; 64'b0000000000000000000000000000000000000000000000001000000000000000, 64'b0000000000000000000000000000000000000000000000010100000000000000: q1= 17'h708e; default: q1= 17'h1896c; endcase end
  assign o = {q0, q1};
endmodule

module case_999500020(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [91:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  wire [23:0] bus0 = {d, e};
  wire [33:0] w0_o;
  case_999500020_u0 u0(.clk(clk), .hi(bus0[9:9] ^ {d, e}), .k(bus0[22:19]), .a(bus0[17:1]), .o(w0_o));
  wire [57:0] bus1 = {w0_o, bus0};
  wire [33:0] w1_o;
  case_999500020_u0 u1(.clk(clk2), .hi(bus1[5:5]), .k(bus1[39:36] ^ {d, e}), .a(bus1[47:31]), .o(w1_o));
  assign o = {w1_o, bus1};
endmodule
