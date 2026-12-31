
module clocking_blk (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
default clocking cb @(posedge clk); endclocking always_ff @(posedge clk) y <= d; assert property (disable iff (!rst_n) v |-> ##1 y == $past(d));
endmodule
