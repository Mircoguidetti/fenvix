// un3 array eq
module t(input [31:0] s, output logic g, h); logic [1:0] m [0:1], n [1:0]; assign m[0]=s[1:0]; assign m[1]=s[3:2]; assign n[1]=s[5:4]; assign n[0]=s[7:6]; 
assign g = n == m; assign h = n[1] == m[0] && n[0] == m[1]; endmodule
