module v1x(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); f = 0; for (int i = 1; i < 256; i = i << 1) f[$clog2(i) ^ 1] = y[$clog2(i)]; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
