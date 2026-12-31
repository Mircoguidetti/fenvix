// every index is looked at before: j + b is less than 5, a less than 5
module f1h(input logic clk, input logic we, input logic [2:0] a, b, input logic [2:0] d, output logic [4:0][4:0][3:0] x);
  int t; assign t = a + b;
  always_ff @(posedge clk) if (we && t >= 0 && t < 5) for (int j = 0; j < 5; j++) if (d[j % 3]) x[t][j][3:1] <= d;
endmodule
