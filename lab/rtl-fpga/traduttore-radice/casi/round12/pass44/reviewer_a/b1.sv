module b1(input [1:0] ck, input en, input [7:0] d, output logic [7:0] q, r, output logic t);
 wire g = ck[0] & en; wire [7:0] m = g ? d : ~d; logic [7:0] k; always_comb k = ck[1] ? q : d;
 always_ff @(posedge ck[0]) q <= m; always_ff @(posedge ck[1]) begin r <= k + {8{g}}; t <= ck[0]; end
endmodule
