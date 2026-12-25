module im3(input clk, input [7:0] a, output logic r, output logic [7:0] n);
 logic [7:0] cnt; function automatic logic [7:0] f(input [7:0] x); cnt = cnt + 1; return x; endfunction
 always_ff @(posedge clk) begin cnt = cnt + a; r <= 15'h0100 == 15'(f(a)); n <= cnt; end
endmodule
