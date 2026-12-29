module iu(input clk, input a, b, e, input [3:0] d, output logic [3:0] q, output logic [3:0] h, output o);
 logic [1:0] xc; always_ff @(posedge clk) xc <= {a, b}; wire x = xc[1], c = xc[0];
 
 always_ff @(posedge clk) h <= d;
 always @(posedge x iff c) q <= q + d;
 assign o = x ^ c;
endmodule
