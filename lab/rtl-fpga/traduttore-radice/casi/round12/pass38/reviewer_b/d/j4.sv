module j4(input clk, input signed [15:0] pos, r, input [7:-8] tap, input [8:1] v, input [15:0] ad, ba, output logic o);
 always_ff @(posedge clk) o <= (16'(pos - r) + 16'd8 < 16'd16) ? tap[pos - r] : 1'b0;
endmodule
