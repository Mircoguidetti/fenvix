module n4sub #(parameter W = 8, parameter INIT = 0, parameter logic [W-1:0] RV = '1)(input logic clk, rst_n, input logic [W-1:0] d, output logic [W-1:0] q, output logic [W-1:0] c);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= RV; else q <= d + INIT; assign c = W'(INIT); endmodule
module n4(input logic clk, rst_n, input logic [15:0] d, output logic [15:0] a, b, c, e);
  n4sub #(.W(16)) u0(.clk,.rst_n,.d,.q(a),.c()); n4sub #(16, 1'b0, 16'h1234) u1(.clk,.rst_n,.d,.q(b),.c(c)); n4sub #(.W(16), .INIT(16'hffff)) u2(clk,rst_n,d,e,); endmodule
