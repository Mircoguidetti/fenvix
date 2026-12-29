module iz(input clk, input a, b, e, input [3:0] d, output logic [3:0] q, output logic [3:0] h, output o);
 logic x; logic [2:0] cn; always_ff @(posedge clk) begin x <= a; cn <= cn + b; end wire c = cn[1] ^ e;
 
 always_ff @(posedge clk) h <= d;
 always @(posedge x iff c) q <= q + d;
 assign o = x ^ c;
endmodule
