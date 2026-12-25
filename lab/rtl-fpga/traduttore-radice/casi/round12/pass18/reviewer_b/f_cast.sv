module t_cast(input [3:0] a, b, output [7:0] y); assign y = 8'(a + b); endmodule
module t_cast2(input clk, input [7:0] a, b, output logic [7:0] avg, output logic over); 
 always_ff @(posedge clk) begin avg <= 9'(a + b) >> 1; over <= 9'(a + b) > 9'd200; end endmodule
