module aa3(input clk, input [7:0] d, output logic [7:0] q, output logic [7:0] y);
 logic en; wire e2 = en; initial begin en = 1; en <= 0; end
 logic [7:0] t; always_comb t = e2 ? d : 8'd3;
 always_ff @(posedge clk) begin y <= q + t; q <= t; end
endmodule
