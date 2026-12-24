module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y [2], output logic [7:0] z);
 logic [7:0] g; wire [7:0] w = g ^ 8'h0f;
 function automatic logic [7:0] f(input [7:0] x); g = g + x; return x ^ 8'h55; endfunction
 always_ff @(posedge clk) y <= '{w + f(a), 8'(f(b) - w)};
 assign z = g;
endmodule
