module t_zf(input clk, input a, b, output logic o); wire w = a; always_ff @(posedge clk) o <= (w === 1'bz) ? b : w; endmodule
