interface f(input clk); logic [7:0] d; function automatic logic [7:0] rev(); for (int i = 0; i < 8; i++) rev[i] = d[7-i]; endfunction endinterface
module n6(input clk, input [7:0] d, output logic [7:0] y); f k(clk); assign k.d = d; assign y = k.rev(); endmodule
