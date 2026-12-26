
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 assign g=$signed(a)-$signed(b)>0; assign h={~a[7],a[6:0]}>{~b[7],b[6:0]};
endmodule
