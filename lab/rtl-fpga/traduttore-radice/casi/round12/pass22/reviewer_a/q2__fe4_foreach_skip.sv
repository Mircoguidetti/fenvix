// fe4 foreach skip
module t(input [31:0] s, output logic [7:0] g, h); logic [7:0] m [2][2]; always_comb begin {m[0][0],m[0][1],m[1][0],m[1][1]} = s; end
always_comb begin g = 0; foreach (m[,j]) g += m[1][j]; end
assign h = m[1][0] + m[1][1]; endmodule
