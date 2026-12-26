primitive mx(o,s,x,z); output o; input s,x,z; table 0 1 ?:1; 0 0 ?:0; 1 ? 1:1; 1 ? 0:0; ? 1 1:1; ? 0 0:0; endtable endprimitive
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire p; mx m(p,a[0],a[1],a[2]); assign y=p; assign r=a[0]?a[2]:a[1];

endmodule
