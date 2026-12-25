module s3(input clk, input [2:0] u, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8];
 always_ff @(posedge clk) m[u + 1] <= d;
 assign o = m[u[2:0]];
endmodule
