module k1(input clk, rst, input [3:0] c, input [7:0] b, a, output logic [2:0] p, output [1:0] vw);
 logic [1:0] ca; assign ca = {p[0], p[0] ? p[2] : p[1]}; assign vw = ca;
 always_ff @(posedge clk or posedge rst) if (rst) p <= 0; else if (c[3] & b[4]) begin automatic logic [1:0] w = a[7] ? a[1:0] : ca; p[0] <= !w[1]; if (w[1]) p[2] <= !w[0]; else p[1] <= ~w[0]; end
endmodule
module k2(input clk, rst, input [3:0] c, input [7:0] b, a, output logic [2:0] p, output [1:0] vw);
 logic [1:0] ca; assign ca = {p[0], p[0] ? p[2] : p[1]}; assign vw = ca;
 always_ff @(posedge clk or posedge rst) if (rst) p <= 0; else if ((((-8 / 5) <= (c >>> 3)) & b[4])) begin automatic logic [1:0] w = a[7] ? a[1:0] : ca; p[0] <= !w[1]; if (w[1]) p[2] <= !w[0]; else p[1] <= ~w[0]; end
endmodule
