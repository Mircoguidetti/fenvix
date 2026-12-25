module t(input clk, input [3:0][7:0] x, output logic [31:0] y); logic [7:0] m [4]; assign {>>{m}} = x; always_ff @(posedge clk) y<={m[0],m[1],m[2],m[3]}; endmodule
