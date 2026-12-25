module t_real(input clk, input [7:0] a, output logic [7:0] y); assign y = $rtoi(a * 0.5); endmodule
