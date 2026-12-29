module w4 #(parameter R=10, C=10)(input logic clk, en, input logic [C-1:0][7:0] x, input logic [3:0] rs, cs, output logic [7:0] q, output logic [C-1:0][7:0] bot);
  logic [7:0] g [R+1][C]; for (genvar c=0;c<C;c++) assign g[0][c] = x[c]; for (genvar r=0;r<R;r++) for (genvar c=0;c<C;c++) begin : p logic [7:0] w; always_ff @(posedge clk) if (en) w <= g[r][c] ^ 8'(r*c); assign g[r+1][c] = w; end
  assign q = g[rs][cs]; for (genvar c=0;c<C;c++) assign bot[c] = g[R][c];
endmodule
