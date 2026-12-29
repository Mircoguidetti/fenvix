interface bif; logic [3:0] a, q; endinterface
module b3(input clk, bif i, output logic [3:0] q);
 always_ff @(posedge clk) begin q <= i.a; i.q <= i.a + 1; end
endmodule
