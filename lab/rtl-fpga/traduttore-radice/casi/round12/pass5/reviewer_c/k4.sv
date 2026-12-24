module k4(input clk, rst, input [3:0] a, input [1:0] i, output logic [3:0][7:0] y);
  always @(posedge clk) if (rst) y <= '0; else begin
    y[i] = {a, a}; y[a[1:0]][a[3:1]] <= a[0];
  end
endmodule
