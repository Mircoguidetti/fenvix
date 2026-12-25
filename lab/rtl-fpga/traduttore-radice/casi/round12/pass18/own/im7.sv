module im7(input clk, input [7:0] a, output logic r, output logic [7:0] n, m);
 logic [7:0] cnt; function automatic logic [7:0] f(input [7:0] x); cnt = cnt + 1; return x; endfunction
 always_ff @(posedge clk) begin r <= f(a) == 8'd3 && f(a + 1) > 2; m <= (f(a) & 8'hf0) + 1; if (f(a) < 4) n <= 4'(f(a)); end
endmodule
