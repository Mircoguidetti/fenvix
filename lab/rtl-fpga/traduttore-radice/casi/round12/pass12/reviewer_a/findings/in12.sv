module in12(input clk, input [7:0] d, output logic [7:0] q, output logic [7:0] y);
 logic en; logic [7:0] s; initial begin en = 1; s = 9; en <= 0; end always_ff @(posedge clk) s <= d;
 always_latch if (en) q = s;
 always_ff @(posedge clk) begin y <= q + d; if (d == 77) en <= 1; else en <= 0; end
endmodule
