
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic [7:0] T[4]='{1,2,3,4}; for (genvar i=0;i<4;i++) assign g[8*i+:8]=T[i[1:0]]; assign h=32'h04030201;
endmodule
