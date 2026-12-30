module sub(input clk, rst, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk or posedge rst) if (rst) q <= 8'h55; else q <= d; endmodule
module b2(input clk [3], input [7:0] d, output [7:0] q [3], output logic [7:0] n);
 wire z = 0;
 sub u [2:0](.clk({clk[2],clk[1],clk[0]}), .rst(z), .d(d), .q(q));
 always @(q[0] or posedge z) n = q[0] + q[1];
endmodule
