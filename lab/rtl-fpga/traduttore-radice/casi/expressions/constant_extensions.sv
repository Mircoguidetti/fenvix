module constant_extensions(input clk, input [3:0] a, input signed [3:0] b, output reg [31:0] q, output reg [31:0] r, output reg [31:0] s, output reg [31:0] t, output reg [31:0] u, output reg [31:0] v, output reg [31:0] w, output reg [31:0] x, output reg [31:0] y);
 localparam signed [3:0] PS = -3; localparam signed [7:0] PP = -100;
 always @(posedge clk) begin q <= (a[0] ? PS : 5'sd9) + a; r <= -PS + a; s <= (PS + 4'sd1) + a; t <= (PS + 4'sd1) + b; u <= (PS >>> 1) + a; v <= (PS * PP) + b; w <= $signed(4'hA) + a; x <= $unsigned(PS) + b; y <= ((PS)) - a + 2'sd2; end
endmodule
