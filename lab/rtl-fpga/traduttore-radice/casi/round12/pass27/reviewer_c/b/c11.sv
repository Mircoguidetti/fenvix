module top(input clk, input clk2, input [3:0] a, output logic [3:0] y);
 logic [1:0] s; always_ff @(posedge clk) s <= {s[0], clk2};
 wire up = s[0] & ~s[1]; always_ff @(posedge up) y <= a;
endmodule
