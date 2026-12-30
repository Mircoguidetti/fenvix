module cff(output reg q, input d, c, r); parameter INIT = 1'b0; always @(posedge c or posedge r) if (r) q <= INIT; else q <= d; endmodule
module p2(input clk, rst, d, output q); cff #(.INIT(1'b1)) ff(q, d, clk, rst); endmodule
