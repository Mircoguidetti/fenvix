
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire [3:0] p=a[3:0], q=b[3:0]; assign g=(p-q)>0; wire [31:0] z={28'd0,p}-{28'd0,q}; assign h=z!=0;
endmodule
