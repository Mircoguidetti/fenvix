module case_1088(input logic [1:0] i0, input logic [1:0] i1, input logic [1:0] i2, input logic [15:0] a,b, input logic c0,c1,c2,clk, output logic [15:0] o1, output logic [3:0] o2, output logic [0:0] o3,o4);
 logic [15:0] v; logic [1:0][1:0][0:0] t; logic [0:0] m [2][2];
 always_ff @(posedge clk) begin t[1][0] <= 1'(1'(a+b) - 1'(a));
 t[1][0] <= 1'(1'(t[1][1]) ^ 1'(m[i0<2?i0:0][1]));
 m[(i2%2)][1] <= 1'(1'(b>>5) ^ a[0]);
 m[(i0%2)][0] <= 1'(a); end
 assign o4='0;
 assign o1=v; assign o2=t; assign o3=m[(i2%2)][(i0%2)];
endmodule
