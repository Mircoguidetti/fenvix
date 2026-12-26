// un5 variable slice
module t(input [31:0] s, output logic [15:0] g, h); logic [7:0] m [4], n [2]; assign m[0]=s[7:0]; assign m[1]=s[15:8]; assign m[2]=s[23:16]; assign m[3]=s[31:24];
assign n = m[s[0] +: 2]; assign g = {n[0], n[1]}; assign h = s[0] ? {m[1], m[2]} : {m[0], m[1]}; endmodule
