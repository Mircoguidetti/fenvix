module b2(input [3:0] ck, input en, input [7:0] d, output logic [7:0] q, r, l, output logic t);
 wire [1:0] p = ck[2:1]; wire g = p[0] ^ ck[3]; logic [7:0] m; always_latch if (!ck[1]) m = d; 
 always_ff @(posedge ck[1]) q <= m ^ {8{g}}; always_ff @(posedge p[1] or negedge ck[3]) if (!ck[3]) r<='0; else r <= m + q; 
 always_ff @(negedge ck[1]) begin l <= r; t <= g; end
endmodule
