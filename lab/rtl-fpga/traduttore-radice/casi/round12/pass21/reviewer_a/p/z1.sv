 module p(input oe,d,output q); wire bus; assign bus=oe?d:1'bz; assign q=bus; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire q; p u(c,a[0],q); wire bus=a[1]; assign g=(bus===1'bz)+2*q*0; assign h=0;
endmodule
