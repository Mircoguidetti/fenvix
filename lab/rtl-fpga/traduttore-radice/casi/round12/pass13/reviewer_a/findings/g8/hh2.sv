module hh2(input clk, en, input [7:0] a, output logic [7:0] y, z); logic r; initial begin r = 0; r <= 1; end
 always @* if (r) y = a; always_ff @(posedge clk) begin r <= en; z <= y; end endmodule
