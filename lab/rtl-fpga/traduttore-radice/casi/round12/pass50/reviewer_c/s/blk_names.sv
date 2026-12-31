
module blk_names (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_ff @(posedge clk) begin : p1 logic [15:0] t; t = d; for (int i = 0; i < 2; i++) begin : lp logic [15:0] u; u = t ^ (e >> i); t = u + 1; end y <= t; end
endmodule
