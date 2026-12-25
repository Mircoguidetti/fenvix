module im5(input clk, input [7:0] a, input [1:0] b, output logic [7:0] r, output logic [7:0] n);
 logic [7:0] cnt; function automatic logic [3:0] f(input [7:0] x); cnt = cnt + 1; return x[3:0]; endfunction
 always_ff @(posedge clk) begin cnt = cnt + a; r <= ({4'b0, f(a)} << 4 | a) & 8'h0f; n <= cnt; end
endmodule
