//C clk=2@0
module c_n_half_2(input clk, rst_n, input [15:0] a, b, c, input [3:0] x, output logic [15:0] o5, output logic [15:0] o7);
  function automatic logic [15:0] f1(input logic [15:0] p0); logic [15:0] t; t = p0; for (int i2=0;i2<3;i2++) begin if (t[i2]) return t + i2; t = t ^ (p0 >> 1); end return t; endfunction
  logic [15:0] t3, t4;
  always_comb begin t3 = (a - 16'd0); t4 = (b | (~b)); t4 += t4; t4 = (b & (a | b)); t3 ^= (a ^ (b | c)); o5 = {c[14:0],x[0]}; end
  logic [15:0] t6;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) o7 <= 3; else begin t6 = (c >> 1); for (int i8=0; i8<4; i8++) begin : L9 t6 = (c - 16'd4); t6 = f1((o5 ^ t6)); t6[0] = (o5 | (^a ? o5 : 16'(i8))); if (b[i8]) continue;   end t6[7:0] = (b >> 1); o7 <= a; end
endmodule
