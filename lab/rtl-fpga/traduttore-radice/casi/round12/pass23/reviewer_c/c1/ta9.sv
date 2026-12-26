
module ta9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] p,q; always_comb {p,q}=a[7:0]; logic [7:0] m[2]; always_comb {m[0],m[1]}=a; assign y={q,p,m[1],m[0]}; assign e={a[3:0],a[7:4],a[7:0],a[15:8]}; endmodule 
