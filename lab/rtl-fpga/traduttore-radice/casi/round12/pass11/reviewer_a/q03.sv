module q03(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] r, s;
 always_ff @(posedge clk) begin r <= a; s <= a; y <= r / s; end
endmodule
