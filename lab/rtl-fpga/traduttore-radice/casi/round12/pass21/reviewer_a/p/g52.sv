
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam N=0; assign g={a,{N{b}},c}; assign h={a,c};
endmodule
