module k2(input clk, input [3:0] a, input [1:0] i, output logic [7:0] y);
  logic [7:0] m [0:3];
  always @(posedge clk) begin
    m[i][a[2:0]] <= a[3];
    m[i][7:4] <= a;
    if (a[0]) m[i][a[2:1]] <= 1;
  end
  assign y = m[a[1:0]];
endmodule
