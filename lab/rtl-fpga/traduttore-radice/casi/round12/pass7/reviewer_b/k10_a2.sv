//C clk=2
module a2(input clk, input [0:0] i, input [7:0] a, b, output logic [31:0] y); logic [3:0][7:0] m; always_comb begin m[0] = a; m[1] = b; m[{1'b0,i}] = 8'h3; end always_comb begin m[2] = b; m[3] = a; m[{1'b1,i}] = 8'h5; end assign y = {m[3],m[2],m[1],m[0]}; endmodule
