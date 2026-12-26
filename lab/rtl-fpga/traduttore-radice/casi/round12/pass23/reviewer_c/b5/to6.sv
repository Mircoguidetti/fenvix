
module to6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [3:0] s; assign s=a; function automatic logic [15:0] f(input logic [15:0] q); return q; endfunction assign y=f(s**2+b); wire [15:0] ss={12'd0,a[3:0]}; wire [15:0] q=ss*ss+b; assign e=q; endmodule 
