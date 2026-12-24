module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y [2], output logic [7:0] z);
 logic [7:0] g; logic [7:0] w; assign z = w;
 function automatic logic [7:0] f(input [7:0] x); g = a + x; return g ^ 8'h55; endfunction
 assign w = g ^ 8'h0f;
 always_comb y = '{b, w + f(b)};
endmodule
