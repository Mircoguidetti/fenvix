module sub(input [7:0] a, output o); typedef enum logic [1:0] {A,B} st; st s; assign s=st'(a[1:0]); assign o=s==B; endmodule
module t(input clk, input [7:0] a, output y, z); typedef enum logic [2:0] {C,D} st; st s; assign s=st'(a[2:0]); case_ #(st'(1)) u(s,y); sub q(a,z); endmodule
module case_ #(parameter logic [2:0] P=0)(input [2:0] s, output o); assign o=s==P; endmodule
