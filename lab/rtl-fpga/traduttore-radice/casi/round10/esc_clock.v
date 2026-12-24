// a clock whose name is an escaped one, as in the netlists written by synthesis tools
module esc_clock(input \clk[0] , input d, output reg q); always @(posedge \clk[0] ) q <= d; endmodule
