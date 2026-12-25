module ga1(input clk, input [7:0] a, input en, output logic [7:0] y, z, output logic o, p, q);
 always_ff @(posedge clk) begin y <= $past(a, 3); z <= $past(a, 2, en); o <= $rose(a[0]) | $fell(a[1]) & $stable(a[3:2]); p <= $changed(a); q <= $past(y[0] ^ en); end
endmodule
