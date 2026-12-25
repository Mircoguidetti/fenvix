module t(input clk, input [6:0] d, output [27:0] o);
 wire [6:0] sd [2]; assign sd[0]=d; assign sd[1]=7'd61-d; wire [6:0] a [1:4][2]; wire [6:0] b [8:5][2];
 src x [1:0] (.data(sd), .value(a[2:3])); src y [1:0] (.data(sd), .value(b[7:6])); assign o={a[2][0],a[3][1],b[7][0],b[6][1]};
endmodule
module src(input [6:0] data, output wire [6:0] value[2]); assign value='{data,~data}; endmodule
