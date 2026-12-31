
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [31:0] d; always_ff @(posedge clk) d <= a; assign y = d; property p; @(posedge clk) en; endproperty cover property (p);
endmodule
