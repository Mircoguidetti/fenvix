module t_blkself2(input clk, input [7:0] a, output logic [31:0] o); logic [7:0] m [4]; always_ff @(posedge clk) begin m[1:3] = m[0:2]; m[0] = a; end assign o = {m[3],m[2],m[1],m[0]}; endmodule
