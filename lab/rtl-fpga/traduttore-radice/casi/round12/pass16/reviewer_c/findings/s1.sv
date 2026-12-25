module s1(input clk, input signed [3:0] a, input [3:0] u, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8];
 always_ff @(posedge clk) if (a < 4'd8) m[0] <= d; else m[u + 1] <= d;
 assign o = m[u[2:0]];
endmodule
