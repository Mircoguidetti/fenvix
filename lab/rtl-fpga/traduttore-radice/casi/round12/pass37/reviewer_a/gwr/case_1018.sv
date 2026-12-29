module case_1018(input logic [1:0] i0, input logic [1:0] i1, input logic [1:0] i2, input logic [11:0] a,b, input logic c0,c1,c2,clk, output logic [11:0] o1, output logic [35:0] o2, output logic [2:0] o3,o4);
 logic [11:0] v; logic [3:0][2:0][2:0] t; logic [2:0] m [4][3];
 always_ff @(posedge clk) begin v[11+:1] <= 1'(c0^c1 & 1'(a));
 if(c2) begin m[(i1%4)][(i0%3)] <= 3'(3'(m[3][2]) & 3'(v)); end
 v[0] <= c0^c1;
 v[2+:3] <= 3'(a+b);
 v[(i2%12)] <= 1'(1'(a) ^ ^v); end
 assign o4='0;
 assign o1=v; assign o2=t; assign o3=m[(i0%4)][(i2%3)];
endmodule
