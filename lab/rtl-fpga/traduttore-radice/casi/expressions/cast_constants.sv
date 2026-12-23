module cast_constants(input clk, input [3:0] a, input signed [3:0] b, output reg [31:0] q, output reg [31:0] r, output reg [31:0] s, output reg [31:0] t, output reg [31:0] u, output reg [31:0] v, output reg [31:0] w, output reg [31:0] x, output reg [31:0] y);
 localparam signed [3:0] PS = -3; localparam signed [7:0] PP = -100;
 always @(posedge clk) begin q <= shortint'('1) | a; r <= signed'(4'd9) + a; s <= signed'(4'd9) + b; t <= 4'(PP) + a; u <= 4'(PP) + b; v <= byte'(PS) * a; w <= byte'(PS) * b; x <= unsigned'(PS) + b; y <= shortint'(byte'(PP)) ^ {a}; end
endmodule
