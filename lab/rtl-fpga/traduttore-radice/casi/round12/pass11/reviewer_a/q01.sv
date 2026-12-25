module q01(input clk, input [7:0] a, output [7:0] y);
 logic [7:0] r, s;
 always_ff @(posedge clk) r <= a;
 always_ff @(posedge clk) s <= a;
 assign y = r / s;
endmodule
