module sshift_ctx(input clk, input signed [7:0] a, input [4:0] n, input u, output [15:0] p, q, r, output signed [15:0] s, output [15:0] t);
  assign p = a >>> n;
  assign q = u ? a >>> n : 16'h0;
  assign r = {a >>> n};
  assign s = (a <<< 3) >>> n;
  assign t = $signed(a >>> n) + 16'sd1;
endmodule
