module ffr(input clk, input rst, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk or posedge rst) if (rst) q <= 4'd9; else q <= d; endmodule
module cs2(input clk, input [3:0] a, output [3:0] y); ffr u(.clk(clk), .rst(1'b1), .d(a), .q(y)); endmodule
