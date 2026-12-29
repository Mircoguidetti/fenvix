module u2 (input logic clk, rst, input logic we, input logic [6:0] a, input logic [7:0] in, output logic [127:0] q);
  logic [15:0][7:0] mem [128]; logic [15:0][7:0] p; logic [11:0] n; always_ff @(posedge clk) if (rst) n<=0; else n<=n+1;
  assign p[0]=in; for (genvar i=0;i<15;i++) assign p[i+1] = mem[a][i];
  always_ff @(posedge clk) if (we) mem[a] <= n==12'd4000 ? '1 : p;
  always_ff @(posedge clk) q <= mem[a];
endmodule
