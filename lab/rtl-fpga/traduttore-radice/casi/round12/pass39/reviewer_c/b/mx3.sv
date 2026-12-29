// two unrelated clocks, h[0] comb from a blocking var; negative index range
// CLK=clk=6,ck2=10@3 
module mx3(input clk, input ck2, input [7:0] d, input signed [2:0] i, output logic [7:0] q, output [7:0] r);
 logic [7:0] h [-1:2]; logic [7:0] t;
 always_ff @(posedge clk) begin t = d + 1; end
 always_comb h[-1] = t ^ h[2];
 always_ff @(posedge clk) begin h[0] <= h[-1]; end
 always_ff @(posedge ck2) begin h[1] <= h[0]; h[2] <= h[1] + h[-1]; end
 always_ff @(posedge clk) q <= h[i];
 assign r = h[2];
endmodule
