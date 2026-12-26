
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 for (genvar i=0;i<4;i++) begin : L wire [7:0] v; if (i==0) assign v=a; else assign v=L[i-1].v+b; end assign g=L[3].v; assign h=8'(a+b+b+b);
endmodule
