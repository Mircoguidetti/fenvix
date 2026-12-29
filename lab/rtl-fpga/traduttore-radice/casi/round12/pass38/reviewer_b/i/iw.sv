module iw(input clk, input a, b, e, input [3:0] d, output logic [3:0] q, output logic [3:0] h, output o);
 logic x, cc; always @(posedge clk) begin x <= a; cc = b; end wire c = cc | h[0];
 
 always_ff @(posedge clk) h <= d;
 always @(posedge x iff c) q <= q + d;
 assign o = x ^ c;
endmodule
