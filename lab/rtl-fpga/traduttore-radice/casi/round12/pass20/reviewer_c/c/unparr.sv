module t_unparr(input clk, input [31:0] a, output logic [31:0] o); typedef logic [7:0] b4 [4]; b4 m; always_comb begin m = b4'({<<8{a}}); end assign o = {m[0],m[1],m[2],m[3]}; endmodule
