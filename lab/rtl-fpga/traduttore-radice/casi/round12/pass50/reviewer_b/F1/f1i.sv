module f1i(input logic clk, input logic we, input logic [2:0] a, b, c, input logic [2:0] d, output logic [4:0][4:0][3:0] x);
  int t, u; assign t = a + b, u = b + c;
  always_ff @(posedge clk) if (we && t >= 0 && t < 5 && u >= 0 && u < 5) x[t][u][3:1] <= d;
endmodule
