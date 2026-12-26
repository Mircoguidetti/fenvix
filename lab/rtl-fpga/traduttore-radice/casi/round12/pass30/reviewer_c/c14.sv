module rom(input clk, input logic [7:0] seed = 8'hff, input [1:0] i, output logic [7:0] q);
 logic [7:0] m [4]; initial begin m[0] = seed; m[1] = seed ^ 8'h55; m[2] = seed + 1; m[3] = ~seed; end
 always_ff @(posedge clk) q <= m[i];
endmodule
module c14(input clk, input [1:0] i, output [7:0] a, b); rom u(.clk, .seed(8'h10), .i, .q(a)); rom v(.clk, .i, .q(b)); endmodule
