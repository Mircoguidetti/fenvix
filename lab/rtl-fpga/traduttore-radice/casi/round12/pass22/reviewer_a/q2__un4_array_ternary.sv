// un4 array ternary
module t(input [31:0] s, output logic [15:0] g, h); logic [7:0] m [0:1], n [1:0], o [2]; assign m[0]=s[7:0]; assign m[1]=s[15:8]; assign n[1]=s[23:16]; assign n[0]=s[31:24]; 
assign o = s[0] ? m : n; assign g = {o[0],o[1]}; assign h = s[0] ? {m[0],m[1]} : {n[1],n[0]}; endmodule
