module t (input logic clk, input logic [2:0] c, input logic [7:0] d, input logic [3:0][4:0] m, output logic [3:0][7:0] g);
  task automatic col(input int j, input logic [7:0] v); for (int i = 0; i < 4; i++) if (m[i][j]) g[i] <= g[i] ^ v; endtask
  always @(posedge clk) if (c < 5) col(c, d);
endmodule
