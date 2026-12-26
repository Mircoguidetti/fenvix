// ia3 instance array on unpacked
module sub(input [7:0] p, output [7:0] o); assign o = p + 1; endmodule
module t(input [31:0] s, output [15:0] g, h); logic [7:0] m [0:1], n[1:0]; assign m[0]=s[7:0]; assign m[1]=s[15:8]; sub u[1:0](m, n); assign g = {n[1],n[0]}; assign h = {8'(m[0]+1), 8'(m[1]+1)}; endmodule
