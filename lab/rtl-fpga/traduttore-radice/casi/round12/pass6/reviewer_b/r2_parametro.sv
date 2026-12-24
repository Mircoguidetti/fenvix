module r2_parametro #(parameter EN = 0)(input clk, input [7:0] a, output [7:0] z, output reg [7:0] y);
 // a feature switched off by a parameter
 reg [7:0] st; initial st = 8'hff; always @(*) st = EN ? a : 8'h00; assign z = st; always @(posedge clk) y <= st + a;
endmodule
