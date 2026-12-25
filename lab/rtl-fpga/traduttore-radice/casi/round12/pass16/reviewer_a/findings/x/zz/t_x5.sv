module t_x5(input clk, input a, output logic o); always_ff @(posedge clk) o <= a === 1'bx ? 1'b1 : a; endmodule
