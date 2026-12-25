//T d_bufif
module d_bufif(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
wire t; bufif1 b0(t,a[0],s); bufif0 b1(t,b[0],s); assign y={7'b0,t}; wire [7:0] w; and g[7:0](w,a,b); xnor x1(z[8],a[1],b[1],s); assign z[7:0]=w; assign z[15:9]=0;
endmodule
