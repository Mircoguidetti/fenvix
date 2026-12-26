// h12 parameter array packed ascending
module t(input [7:0] a, output [31:0] g, h); localparam bit [0:3][7:0] U = 32'h04030201; for (genvar i=0;i<4;i++) assign g[8*i +: 8] = a + U[i]; assign h = {8'(a+1), 8'(a+2), 8'(a+3), 8'(a+4)}; endmodule
