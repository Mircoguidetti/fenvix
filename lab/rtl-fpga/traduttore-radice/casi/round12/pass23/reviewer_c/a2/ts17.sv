
module ts17(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] v; assign v=a; always_comb begin y=v; begin logic [7:0] v; v=3; y=y+v; end end assign e=64'(a[7:0])+3; endmodule 
