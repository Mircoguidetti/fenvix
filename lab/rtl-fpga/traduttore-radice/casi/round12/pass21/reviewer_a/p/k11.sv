 interface I; logic [7:0] m[0:1]; endinterface 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 I i(); always_comb begin i.m='{a,b}; i.m='{i.m[1],i.m[0]}; end assign g={i.m[0],i.m[1]}; assign h={b,a};
endmodule
