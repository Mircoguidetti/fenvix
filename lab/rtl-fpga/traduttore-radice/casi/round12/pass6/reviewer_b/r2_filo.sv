module r2_filo(input clk, input [7:0] a, output [7:0] z, output reg [7:0] y);
 reg [7:0] st; wire w = 1'b1; initial st = 8'h00; always @(w) st = {7'h20,w}; assign z = st; always @(posedge clk) y <= st + a;
endmodule
