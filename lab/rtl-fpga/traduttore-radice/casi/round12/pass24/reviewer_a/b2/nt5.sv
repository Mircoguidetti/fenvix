module nt5 #(parameter int N = 5)(input clk, input [7:0] d, output logic [7:0] q, output [7:0] w);
function automatic logic [7:0] rev(input logic [7:0] x); for (int i = 0; i < 8; i++) rev[i] = x[7 - i]; endfunction
function automatic logic [N-1:0] g(input logic [N-1:0] x); g = x; for (int i = N-2; i >= 0; i--) g[i] = g[i+1] ^ x[i]; endfunction
function automatic int first(input logic [7:0] x); int i; i = 0; while (i < 8 && !x[i]) i++; return i; endfunction
localparam W = rev(8'h51); localparam logic [N-1:0] G = g(5'h13); localparam F = first(8'h10);
logic [7:0] r; always_ff @(posedge clk) r <= d + G + F; assign q = r; assign w = W;
endmodule
