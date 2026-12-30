module u2 #(parameter N = 4)(input clk, input we, input [7:0] a, b, input [N-1:0][15:0] d, input [7:0] s, output logic [N-1:0][15:0] q);
 logic [N-1:0][15:0] m [N]; 
 always_ff @(posedge clk) begin if (we) for (int i = 0; i < N; i++) m[(a + i) % N][(b + i) % N] <= d[i]; for (int i = 0; i < N; i++) q[i] <= m[i][(s + i) % N]; end
endmodule
