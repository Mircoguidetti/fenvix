
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic signed [3:0] S=15; localparam logic [7:0] X=255; localparam Q=X inside {S}; assign g=Q; assign h=0;
endmodule
