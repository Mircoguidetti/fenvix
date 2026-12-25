module w1 #(parameter N = 128)(input clk, input [N-1:0] a, input [N-1:0] b, input ci, output logic [N-1:0] s, output logic co);
  // ripple adder with intermediate carries in an unpacked array, one process, registered
  logic c [N+1];
  always_comb begin c[0] = ci; for (int i = 0; i < N; i++) c[i+1] = a[i] & b[i] | (a[i] ^ b[i]) & c[i]; end
  always_ff @(posedge clk) begin for (int i = 0; i < N; i++) s[i] <= a[i] ^ b[i] ^ c[i]; co <= c[N]; end
endmodule
