module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, y1, output logic [7:0] z);
 logic [7:0] m [2]; logic [7:0] g; wire [7:0] w = g ^ 8'h0f;
 function automatic logic [7:0] f(input [7:0] x); g = g + x; return x ^ 8'h55; endfunction
 always_ff @(posedge clk) m <= '{b, w + f(a)};
 assign y0 = m[0], y1 = m[1], z = g;
endmodule
