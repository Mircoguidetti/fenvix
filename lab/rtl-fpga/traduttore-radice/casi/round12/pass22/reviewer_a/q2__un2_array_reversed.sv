// un2 array reversed
module t(input [31:0] s, output logic [15:0] g, h); logic [7:0] m [0:1], n [1:0]; assign m[0]=s[7:0]; assign m[1]=s[15:8]; 
assign n = m; assign g = {n[1], n[0]}; assign h = {m[0], m[1]}; endmodule
