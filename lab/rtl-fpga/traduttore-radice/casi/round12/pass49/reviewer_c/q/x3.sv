//C x3 clk=2
module x3 #(parameter N = 80)(input clk, input [N-1:0] a, b, input [N-1:0][7:0] d, output logic [N-1:0][7:0] q); logic [N-1:0] s; logic [N-1:0][7:0] e;
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin s[i] <= a[i] ^ b[i]; e[i] <= d[i]; end always_ff @(posedge clk) for (int i = 0; i < N; i++) q[i] <= s[i] ? -e[i] : e[i]; endmodule
