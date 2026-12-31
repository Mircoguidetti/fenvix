//C n01 clk=2
module sb(input [3:0] a, output logic [3:0] y); assign y = a & (~a + 1'b1); endmodule
module n01 #(parameter N = 4, IT = 2)(input clk, input [N-1:0][N-1:0] rq, output logic [N-1:0][N-1:0] o);
  logic [IT:0][N-1:0][N-1:0] mt; assign mt[0] = '0; assign o = mt[IT];
  for (genvar k = 0; k < IT; k++) begin : it logic [N-1:0][N-1:0] g, rf; logic [N-1:0] im;
    always_comb begin for (int i = 0; i < N; i++) begin im[i] = |mt[k][i]; rf[i] = rq[i] & ~{N{im[i]}}; end mt[k+1] = mt[k] | g; end
    for (genvar i = 0; i < N; i++) sb u(rf[i], g[i]); end
endmodule
