module s29(input clk, rst, input [15:0] d, output logic [15:0] q); // while + nested tasks with ref/inout, void function w/ outputs
 function automatic void step(input logic [15:0] i, output logic [15:0] o, inout logic [3:0] c); o = i ^ (i >> 3); c = c + 1; endfunction
 logic [3:0] c; always_ff @(posedge clk) begin logic [15:0] t; logic [3:0] cc; cc = c; t = d; step(t, t, cc); step(t, t, cc); if (rst) begin q <= 0; c <= 0; end else begin q <= t; c <= cc; end end endmodule
