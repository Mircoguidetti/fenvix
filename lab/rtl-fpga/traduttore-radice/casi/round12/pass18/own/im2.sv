module im2(input clk, input [7:0] a, output logic r, output logic [7:0] n);
 logic [7:0] cnt; function automatic logic [7:0] f(input [7:0] x); cnt = cnt + 1; return x; endfunction
 always_ff @(posedge clk) begin r <= f(a) < 8'd0; n <= cnt; end
endmodule
