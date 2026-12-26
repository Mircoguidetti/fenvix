module t_pwm(input clk, input [7:0] a, output logic o); logic [7:0] c = 0; always @(posedge clk) c <= c + 1'b1; always @(posedge clk) o <= c < a; endmodule
