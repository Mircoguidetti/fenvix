
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic signed [3:0] S=-1; generate if (1) begin : A localparam logic [3:0] S=2; localparam logic [7:0] U=0; end endgenerate localparam logic [7:0] U=0; localparam [7:0] Q=U+S**2; assign g=Q; assign h=225;
endmodule
