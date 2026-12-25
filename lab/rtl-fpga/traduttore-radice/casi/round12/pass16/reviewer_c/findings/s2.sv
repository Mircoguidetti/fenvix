module s2(input clk, input signed [2:0] a, input [2:0] u, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8];
 always_ff @(posedge clk) m[(a > 4'd7) ? u + 4'd3 : 4'd1] <= d;
 assign o = m[u[2:0]];
endmodule
