//C clk=2
module sub(input clk, input logic rst_n = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else q <= a; endmodule
module f5(input clk, input rst_n, input [7:0] a, output [7:0] y, z);
 logic r1, r2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {r2, r1} <= 0; else {r2, r1} <= {r1, 1'b1};
 sub m1(.clk, .rst_n(r2), .a, .q(y)); sub m2(.clk, .rst_n(rst_n), .a, .q(z));
endmodule
