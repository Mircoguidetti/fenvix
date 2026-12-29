module matrix(input logic clk, rst, go, input logic signed [7:0] a [2][3], input logic signed [7:0] b [3][2], output logic signed [17:0] c [2][2], output logic done);
  logic [1:0] k; logic run;
  always_ff @(posedge clk) begin done <= 0;
    if (rst) begin run <= 0; k <= 0; for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) c[i][j] <= 0; end
    else if (go && !run) begin run <= 1; k <= 0; for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) c[i][j] <= 0; end
    else if (run) begin
      for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) c[i][j] <= c[i][j] + a[i][k] * b[k][j];
      if (k == 2) begin run <= 0; done <= 1; end k <= k + 1; end
  end
endmodule
