module e4(input clk, input [3:0] a, output logic [3:0] q, r); localparam E = 0; wire s = !E; always_ff @(posedge s) q <= a; int k; initial begin r = 0; if (a & 0) r = $random; end endmodule
