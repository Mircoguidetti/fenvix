module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y [2], output logic [7:0] z);
 logic [7:0] g; wire [7:0] w = g ^ 8'h0f;
 function automatic logic [7:0] f(input [7:0] x); g = g + x; return g ^ 8'h55; endfunction
 always_ff @(posedge clk) y <= '{b, f(a) - w};
 assign z = g;
endmodule
