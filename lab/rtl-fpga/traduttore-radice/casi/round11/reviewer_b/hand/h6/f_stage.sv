//C clk=2
module f_stage(input clk, input [7:0] i, output [7:0] o, output reg [7:0] q); logic [7:0] s [0:5]; assign s[0] = i; genvar g; for (g = 0; g < 5; g++) begin assign s[g+1] = (s[g] ^ 8'(g * 37)) + s[g]; end assign o = s[5]; always_ff @(posedge clk) q <= s[3]; endmodule
