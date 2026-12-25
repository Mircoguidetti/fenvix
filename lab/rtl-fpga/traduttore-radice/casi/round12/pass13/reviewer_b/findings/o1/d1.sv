module d1(input clk, input [3:0] a, output logic [3:0] q); localparam E = 0; wire s = !E; always_ff @(posedge s) q <= a; endmodule
