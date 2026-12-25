module in13(input clk, input [7:0] d, output logic [7:0] q);
 logic en; logic [7:0] s, p; initial begin s = 9; s <= 4; end always_ff @(posedge clk) s <= d;
 initial begin p = 9; p <= 4; end always_ff @(posedge clk) p <= p + d;
 always_ff @(posedge clk) q <= s + p;
endmodule
