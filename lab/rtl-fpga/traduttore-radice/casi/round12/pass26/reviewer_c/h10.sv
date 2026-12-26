module h10(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
sequence sq; a[0] ##1 b[0]; endsequence property pp; @(posedge clk) sq |=> a[1]; endproperty logic [7:0] e; cover property (pp) e <= e + 1;
always_ff @(posedge clk) begin q <= {$rose(a[0]), $fell(b[0]), $stable(a), $changed(b), $past(a[3:0])}; r <= $past(q, 2); end assign s = 0;
endmodule
