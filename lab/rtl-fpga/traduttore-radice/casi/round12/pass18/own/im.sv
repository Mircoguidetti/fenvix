module im(input clk, input [7:0] a, output logic r, r2, output logic [7:0] n);
 logic [7:0] cnt; function automatic logic [7:0] f(input [7:0] x); cnt = cnt + 1; return x; endfunction
 always_ff @(posedge clk) begin r <= 15'h0100 == 15'(f(a)); n <= cnt; end
 assign r2 = 0;
endmodule
