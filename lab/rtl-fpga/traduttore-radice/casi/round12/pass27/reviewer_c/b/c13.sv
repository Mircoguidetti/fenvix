module top(input clk, input clk2, input [3:0] a, output logic [3:0] y);
 logic [3:0] t; always_comb begin t = a; if (clk2) t = t + 1; end always_ff @(posedge clk) y = t;
endmodule
