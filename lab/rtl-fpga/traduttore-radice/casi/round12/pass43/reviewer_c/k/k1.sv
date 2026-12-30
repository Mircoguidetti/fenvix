module k1 (input logic clk, input logic [7:0] a, b, output logic [7:0] x, y, z, u);
 function [7:0] f(input [7:0] p); f = p ^ b; endfunction
 always @* x = f(a);
 assign y = f(a);
 always_comb begin logic [7:0] t; t = a & b; z = t; end
 logic [7:0] s = 8'h5; always_ff @(posedge clk) begin int n; n = 0; for (int i = 0; i < 8; i++) if (a[i]) n++; u <= n + s; end
endmodule
