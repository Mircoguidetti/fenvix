
module ta15(input clk, en, input [15:0] a, b, output logic [63:0] y, e); struct {logic [7:0] a; logic [3:0] b;} s; always_comb begin s.a=a; s.b=b; end assign y={s.a,s.b}; assign e={a[7:0],b[3:0]}; endmodule 
