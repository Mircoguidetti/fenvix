module in5(input clk, input a, b, e, input [3:0] d, output logic [3:0] q, output logic [3:0] h, output o);
 logic xr; always_ff @(posedge clk) xr <= a; wire x = xr ^ b;
 logic cr; always_ff @(posedge clk) cr <= b; wire c = cr & e;
 always_ff @(posedge clk) h <= d;
 always @(posedge x iff c) q <= q + d;
 assign o = x ^ c;
endmodule
