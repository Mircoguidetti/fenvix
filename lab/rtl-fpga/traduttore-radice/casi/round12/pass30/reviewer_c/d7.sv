module ff(input clk, input rst_n = 1'b1, input d, output logic q); always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 1; else q <= d; endmodule
module d7(input clk, input rst_n, input d, output q); ff u(.clk, .rst_n, .d, .q); endmodule
