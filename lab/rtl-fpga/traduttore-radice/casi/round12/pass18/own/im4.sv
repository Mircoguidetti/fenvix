module im4(input clk, input [7:0] a, output logic [3:0] r, output logic [7:0] n);
 logic [7:0] cnt; function automatic logic [3:0] f(input [7:0] x); cnt = cnt + 1; return x[3:0]; endfunction
 always_ff @(posedge clk) begin cnt = cnt + a; r <= 4'(({4'b0, f(a)} | a) >> 4); n <= cnt; end
endmodule
