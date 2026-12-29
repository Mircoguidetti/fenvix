module w1 #(parameter N=80)(input logic clk, we, input logic [6:0] a, b, input logic [7:0] d, input logic [N-1:0] en, output logic [7:0] q, output logic [N-1:0] z);
  logic [7:0] r [N]; always_ff @(posedge clk) for (int i=0;i<N;i++) if (we && a==i) r[i] <= d; else if (en[i]) r[i] <= r[i] + 1; assign q = r[b]; always_comb for (int i=0;i<N;i++) z[i] = r[i] == 0;
endmodule
