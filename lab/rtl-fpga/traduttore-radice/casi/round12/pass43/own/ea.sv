package qq; localparam int T[4]='{1,2,3,4}; function automatic int g(input int i); return T[i]; endfunction endpackage
module e1 import qq::*; (input clk, input [7:0] a, output logic [7:0] q); localparam P=g(5); always_ff @(posedge clk) for (int i=0;i<4;i++) q[i]<=a[g(i)]^P[0]; endmodule
module e2 import qq::*; (input clk, input [7:0] a, output logic [7:0] q); localparam P=g(3); always_ff @(posedge clk) for (int i=0;i<4;i++) q[i]<=a[g(i)]^P[0]; endmodule
module e3 import qq::*; (input clk, input [7:0] a, output logic [3:0] q, output logic [31:0] z); for (genvar k=0;k<=4;k++) begin logic [g(k):0] y; assign y=a; assign q[k]=^y; end always_ff @(posedge clk) for (int i=0;i<4;i++) z[i+8]<=a[g(i)]; endmodule
module e4 import qq::*; (input clk, input [7:0] a, output logic [3:0] q, output logic [31:0] z); for (genvar k=3;k>=0;k--) begin logic [g(k):0] y; assign y=a; assign q[k]=^y; end always_ff @(posedge clk) for (int i=0;i<4;i++) z[i+8]<=a[g(i)]; endmodule
module c1(input clk, input [7:0] a, output logic [7:0] y,z); wire k=0; wire e=1; assign y=(e ? a : 8'bx)+(k ? 8'd0/a : a); always_comb if(k) z=8'hxx; else z=a+1; endmodule
module c2(input clk, input [7:0] a, output logic [7:0] y,z); wire k=0; wire e=1; assign y=(e ? 8'bx+a : a); always_comb if(e) z=8'hxx+a; else z=a+1; endmodule
module cs(input e, input [7:0] a, output logic [7:0] y); assign y=(e ? a+8'bx : a); endmodule
module c3(input clk, input [7:0] a, output logic [7:0] y,z); cs u(1'b0,a,y); cs v(1'b1,a,z); endmodule
