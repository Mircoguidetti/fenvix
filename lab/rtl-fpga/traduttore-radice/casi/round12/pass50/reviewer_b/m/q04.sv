module q04 #(parameter int N = 4)(input logic clk, input logic [N-1:0][7:0] d, output logic [9:0] s);
  logic [9:0] t [2*N-1]; for (genvar i = 0; i < N; i++) assign t[N-1+i] = 10'(d[i]); for (genvar i = 0; i < N-1; i++) assign t[i] = t[2*i+1] + t[2*i+2]; always_ff @(posedge clk) s <= t[0];
endmodule
