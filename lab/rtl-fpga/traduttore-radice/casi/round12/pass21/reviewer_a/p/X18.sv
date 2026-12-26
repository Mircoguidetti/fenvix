
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic [7:0] T[4]='{1,2,3,4}; always @(posedge clk) assert (T[a[1:0]]!=0) else $error("x"); assign g=a; assign h=a;
endmodule
